// This file performs setup of the PowerSync database
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_config.dart';
import './models/schema.dart';
import './supabase.dart';

final log = Logger('powersync-supabase');

/// Postgres Response codes that we cannot recover from by retrying.
final List<RegExp> fatalResponseCodes = [
  // Class 22 — Data Exception
  // Examples include data type mismatch.
  RegExp(r'^22...$'),
  // Class 23 — Integrity Constraint Violation.
  // Examples include NOT NULL, FOREIGN KEY and UNIQUE violations.
  RegExp(r'^23...$'),
  // INSUFFICIENT PRIVILEGE - typically a row-level security violation
  RegExp(r'^42501$'),
];

/// True when Postgres answered [code] with an error that retrying can't fix.
bool isFatalUploadCode(String? code) =>
    code != null && fatalResponseCodes.any((re) => re.hasMatch(code));

/// Thrown when a queued change can't be uploaded because the signed-in
/// session is missing or is another user's. PowerSync retries later; the
/// change must not be discarded, since the cause is the session, not the data.
class UploadSessionUnavailable implements Exception {
  const UploadSessionUnavailable(this.reason);
  final String reason;

  @override
  String toString() => 'UploadSessionUnavailable($reason)';
}

/// Fails with [UploadSessionUnavailable] unless a session exists and, when
/// the change names its owner ([rowUserId]), it is that user's session.
/// Without this, a request sent after gotrue dropped the session goes out
/// with the anon key and row-level security answers 42501, which looks like
/// a fatal data error.
void requireUploadSession({
  required String? sessionUserId,
  required String? rowUserId,
}) {
  if (sessionUserId == null) {
    throw const UploadSessionUnavailable('no signed-in session');
  }
  if (rowUserId != null && rowUserId != sessionUserId) {
    throw const UploadSessionUnavailable(
        'session belongs to another user than the queued changes');
  }
}

/// Changes that were thrown away because the server refused them for good.
class UploadDiscard {
  const UploadDiscard({
    required this.table,
    required this.code,
    required this.discardedChanges,
  });

  final String table;
  final String? code;

  /// How many of the transaction's changes the server refused and were
  /// dropped; the others were uploaded.
  final int discardedChanges;
}

/// A broadcast stream that keeps events sent while nobody listens and
/// delivers them to the first listener. Uploads and sync start before the
/// app's UI subscribes, and a broadcast stream would drop those events.
class _HeldUntilHeard<T> {
  _HeldUntilHeard() {
    _controller = StreamController<T>.broadcast(onListen: () {
      final held = List<T>.of(_held);
      _held.clear();
      held.forEach(_controller.add);
    });
  }

  late final StreamController<T> _controller;
  final List<T> _held = [];

  Stream<T> get stream => _controller.stream;

  void add(T event) {
    if (_controller.hasListener) {
      _controller.add(event);
    } else {
      _held.add(event);
    }
  }
}

final _uploadDiscards = _HeldUntilHeard<UploadDiscard>();

/// Emits whenever queued changes had to be discarded, so the app can tell
/// the user (a log line alone is invisible to them).
Stream<UploadDiscard> get uploadDiscards => _uploadDiscards.stream;

/// Use Supabase for authentication and data upload.
class SupabaseConnector extends PowerSyncBackendConnector {
  Future<void>? _refreshFuture;

  SupabaseConnector();

  /// Get a Supabase token to authenticate against the PowerSync instance.
  @override
  Future<PowerSyncCredentials?> fetchCredentials() async {
    // Wait for pending session refresh if any
    await _refreshFuture;

    // Use Supabase token for PowerSync
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      return null;
    }

    final user = session.user;

    // Use the access token to authenticate against PowerSync
    final token = session.accessToken;

    // userId and expiresAt are for debugging purposes only
    final userId = user.id;
    final expiresAt = session.expiresAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000);

    return PowerSyncCredentials(
        endpoint: AppConfig.powersyncUrl,
        token: token,
        userId: userId,
        expiresAt: expiresAt);
  }

  @override
  void invalidateCredentials() {
    // Trigger a session refresh if auth fails on PowerSync.
    // Generally, sessions should be refreshed automatically by Supabase.
    // However, in some cases it can be a while before the session refresh is
    // retried. We attempt to trigger the refresh as soon as we get an auth
    // failure on PowerSync.
    //
    // This could happen if the device was offline for a while and the session
    // expired, and nothing else attempt to use the session it in the meantime.
    //
    // Timeout the refresh call to avoid waiting for long retries,
    // and ignore any errors. Errors will surface as expired tokens.
    _refreshFuture = Supabase.instance.client.auth
        .refreshSession()
        .timeout(const Duration(seconds: 5))
        .then((response) {
      return null;
    }, onError: (error) {
      return null;
    });
  }

  void _requireSessionFor(CrudEntry op) {
    requireUploadSession(
      sessionUserId: Supabase.instance.client.auth.currentSession?.user.id,
      rowUserId: op.opData?['user_id'] as String?,
    );
  }

  // Upload pending changes to Supabase.
  @override
  Future<void> uploadData(PowerSyncDatabase database) async {
    // This function is called whenever there is data to upload, whether the
    // device is online or offline.
    // If this call throws an error, it is retried periodically.
    final transaction = await database.getNextCrudTransaction();
    if (transaction == null) {
      return;
    }

    final rest = Supabase.instance.client.rest;
    // Changes the server refused for good. Only those are dropped: the rest
    // of the transaction is still uploaded, so one bad row can't take the
    // changes queued after it with it.
    final refused = <(CrudEntry, PostgrestException)>[];
    // Rows with a refused change: their later changes are dropped too, as
    // they build on a change the server doesn't have.
    final refusedRows = <String, PostgrestException>{};
    String rowOf(CrudEntry op) => '${op.table}/${op.id}';

    // Note: If transactional consistency is important, use database functions
    // or edge functions to process the entire transaction in a single call.
    for (final op in transaction.crud) {
      _requireSessionFor(op);
      final rowRefusal = refusedRows[rowOf(op)];
      if (rowRefusal != null) {
        log.severe('Data upload - discarding $op after its row was refused');
        refused.add((op, rowRefusal));
        continue;
      }
      try {
        final table = rest.from(op.table);
        if (op.op == UpdateType.put) {
          var data = Map<String, dynamic>.of(op.opData!);
          data['id'] = op.id;
          await table.upsert(data);
        } else if (op.op == UpdateType.patch) {
          var data = Map<String, dynamic>.of(op.opData!);
          await table.update(data).eq('id', op.id);
        } else if (op.op == UpdateType.delete) {
          await table.delete().eq('id', op.id);
        }
      } on PostgrestException catch (e) {
        // Error may be retryable - e.g. network error or temporary server
        // error. Throwing here retries the whole transaction after a delay;
        // the changes already sent are upserts, updates and deletes by id,
        // so sending them again is harmless.
        if (!isFatalUploadCode(e.code)) rethrow;

        // A refusal that is really a missing session (gotrue dropped it
        // mid-transaction) must be retried, not discarded.
        _requireSessionFor(op);

        // These errors typically indicate a bug in the application. The
        // user is told (uploadDiscards) instead of the queue being blocked.
        log.severe('Data upload error - discarding $op', e);
        refused.add((op, e));
        refusedRows[rowOf(op)] = e;
      }
    }

    await transaction.complete();
    if (refused.isNotEmpty) {
      final (firstOp, firstError) = refused.first;
      _uploadDiscards.add(UploadDiscard(
        table: firstOp.table,
        code: firstError.code,
        discardedChanges: refused.length,
      ));
    }
  }
}

/// Global reference to the database. Not final: a failed start is retried and
/// opens it again.
late PowerSyncDatabase db;
bool _dbCreated = false;
bool _supabaseReady = false;
StreamSubscription<AuthState>? _authSubscription;

final _syncStartFailures = _HeldUntilHeard<Object>();

/// Emits when syncing could not be started or stopped after a sign-in or
/// sign-out, so the app can tell the user and offer [retrySyncStart].
Stream<Object> get syncStartFailures => _syncStartFailures.stream;

void _reportSyncFailure(Object error, StackTrace stackTrace) {
  log.severe('Sync could not be started', error, stackTrace);
  _syncStartFailures.add(error);
}

/// Tries again to sync as the signed-in user, after a failure reported on
/// [syncStartFailures]. A new failure is reported there again.
Future<void> retrySyncStart() async {
  final userId = getUserId();
  if (userId == null) return;
  try {
    await _connectOrSignOut(userId);
  } catch (e, st) {
    _reportSyncFailure(e, st);
  }
}

bool isLoggedIn() {
  return Supabase.instance.client.auth.currentSession?.accessToken != null;
}

/// id of the user currently logged in
String? getUserId() {
  return Supabase.instance.client.auth.currentSession?.user.id;
}

Future<String> getDatabasePath() async {
  const dbFilename = 'powersync-demo.db';
  // getApplicationSupportDirectory is not supported on Web
  if (kIsWeb) {
    return dbFilename;
  }
  final dir = await getApplicationSupportDirectory();
  return join(dir.path, dbFilename);
}

Future<void> openDatabase() async {
  // Open the local database. A retry after a failed start closes what the
  // failed attempt opened.
  if (_dbCreated) {
    try {
      await db.close();
    } catch (e) {
      log.warning('Could not close the database of the failed start', e);
    }
    _dbCreated = false;
  }
  db = PowerSyncDatabase(
      schema: schema, path: await getDatabasePath(), logger: log);
  _dbCreated = true;
  await db.initialize();

  if (!_supabaseReady) {
    await loadSupabase();
    _supabaseReady = true;
  }

  final startupUserId = getUserId();
  if (isLoggedIn() && startupUserId != null) {
    // If the user is already logged in, connect immediately.
    // Otherwise, connect once logged in.
    await _connectOrSignOut(startupUserId);
  }

  await _authSubscription?.cancel();
  _authSubscription =
      Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
    try {
      await _handleAuthChange(data);
    } catch (e, st) {
      _reportSyncFailure(e, st);
    }
  });
}

Future<void> _handleAuthChange(AuthState data) async {
  {
    final AuthChangeEvent event = data.event;

    if (event == AuthChangeEvent.signedIn) {
      // signedIn also arrives when another browser tab signs in, or when the
      // session is restored. Reconnecting would abort the running sync, so
      // only connect when not already connected as this user.
      final userId = data.session?.user.id;
      if (userId == null) return;
      if (_connector != null && _connectedUserId == userId) return;
      await _connectOrSignOut(userId);
    } else if (event == AuthChangeEvent.signedOut) {
      // Implicit sign out - disconnect, but don't delete data: the user may
      // sign in again and upload what is queued
      _connector = null;
      _connectedUserId = null;
      await db.disconnect();
    } else if (event == AuthChangeEvent.tokenRefreshed) {
      // Supabase token refreshed - trigger token refresh for PowerSync.
      _connector?.prefetchCredentials();
    }
  }
}

SupabaseConnector? _connector;
String? _connectedUserId;

/// Syncs the local database as [userId], after making it theirs
/// ([prepareLocalDatabaseFor]).
Future<void> _connectAs(String userId) async {
  await prepareLocalDatabaseFor(userId);
  _connector = SupabaseConnector();
  _connectedUserId = userId;
  db.connect(connector: _connector!);
}

/// For sessions this app didn't just sign in (restored at startup, other
/// tabs): a database that can't be made this user's ends the session, and
/// the sign-in screen explains it on the next attempt (OTP sign-in checks
/// first, see [prepareLocalDatabaseFor]).
Future<void> _connectOrSignOut(String userId) async {
  try {
    await _connectAs(userId);
  } on OtherAccountHasUnsyncedChanges catch (e) {
    log.warning('Not syncing $userId: $e');
    await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
  }
}

/// Synced tables that hold a `user_id`: who the local data belongs to.
const _userScopedTables = [
  userProfilesTable,
  climbingMetricsTable,
  trainingDevicesTable,
  trainingProfilesTable,
  maxPullSessionsTable,
  trainingSessionTable,
  trainingBreakdownTable,
];

/// Thrown when the local database still holds changes another account has
/// not uploaded: syncing as someone else would send them under the wrong
/// account (and the server would reject and drop them).
class OtherAccountHasUnsyncedChanges implements Exception {
  const OtherAccountHasUnsyncedChanges(this.count);
  final int count;

  String get message =>
      'This device still has $count changes from another account that '
      'have not uploaded. Sign in with that account and let them upload, '
      'or sign out of it and discard them, before using a different account.';

  @override
  String toString() => 'OtherAccountHasUnsyncedChanges($count)';
}

({String userId, Future<void> check})? _preparing;

/// Makes the local database [userId]'s before it syncs: data left by
/// another account (e.g. after its session expired) is cleared first.
/// Throws [OtherAccountHasUnsyncedChanges] when that account still has
/// changes queued. Concurrent calls for one user share one check; a call
/// for another user waits for the running check, then makes its own.
Future<void> prepareLocalDatabaseFor(String userId) {
  final running = _preparing;
  if (running != null && running.userId == userId) return running.check;

  final check = _prepareAfter(running?.check, userId);
  _preparing = (userId: userId, check: check);
  check.whenComplete(() {
    if (identical(_preparing?.check, check)) _preparing = null;
  }).ignore();
  return check;
}

Future<void> _prepareAfter(Future<void>? previous, String userId) async {
  if (previous != null) {
    // Only waiting for it to finish: its failure is reported to its own
    // caller, and this user's check runs either way.
    await previous.then((_) {}, onError: (_) {});
  }
  await _prepare(userId);
}

Future<void> _prepare(String userId) async {
  final rows = await db.getAll(_userScopedTables
      .map((table) => 'SELECT DISTINCT user_id FROM $table')
      .join(' UNION '));
  final owners = rows
      .map((row) => row['user_id'] as String?)
      .whereType<String>()
      .toSet();
  final decision = decideLocalDatabaseOwnership(
    userId: userId,
    owners: owners,
    hasSynced: db.currentStatus.hasSynced == true,
    connectedAsThisUser: _connectedUserId == userId,
  );
  if (decision == LocalDatabaseOwnership.keep) return;

  final pending = await unsyncedChangeCount();
  if (decision == LocalDatabaseOwnership.unknown) {
    // Nothing proves whose the synced data is. Queued changes can't be
    // checked or discarded silently, so keep the database; they upload
    // under the signed-in user.
    if (pending > 0) return;
  } else if (pending > 0) {
    throw OtherAccountHasUnsyncedChanges(pending);
  }
  if (_connectedUserId != null) {
    _connector = null;
    _connectedUserId = null;
  }
  await db.disconnectAndClear();
}

enum LocalDatabaseOwnership {
  /// The database is this user's (or empty and never synced).
  keep,

  /// Rows of another account are stored.
  otherAccount,

  /// It has synced, yet holds no row of any account: whose sync that was is
  /// unknown (PowerSync's synced flag survives a session that ended without
  /// a clear, e.g. an account with no data).
  unknown,
}

/// Decides if the local database must be cleared before syncing as
/// [userId], from the owners of the stored rows ([owners]).
///
/// [LocalDatabaseOwnership.unknown] clears too: otherwise the previous
/// account's "has synced" flag would make this user's empty reads mean
/// "none" instead of "not downloaded yet". The cost: a user who really has
/// no data (e.g. before onboarding) clears and syncs again on each cold
/// start, so reads answer "not synced yet" briefly (offline: until online).
/// Not applied while already connected as this user: the sync that just
/// finished is theirs.
LocalDatabaseOwnership decideLocalDatabaseOwnership({
  required String userId,
  required Set<String> owners,
  required bool hasSynced,
  required bool connectedAsThisUser,
}) {
  if (owners.any((owner) => owner != userId)) {
    return LocalDatabaseOwnership.otherAccount;
  }
  if (owners.isEmpty && hasSynced && !connectedAsThisUser) {
    return LocalDatabaseOwnership.unknown;
  }
  return LocalDatabaseOwnership.keep;
}

/// Number of local changes not yet uploaded to the server.
Future<int> unsyncedChangeCount() async {
  final stats = await db.getUploadQueueStats();
  return stats.count;
}

/// Thrown by [logout] when local changes have not been uploaded yet and the
/// caller did not choose to discard them.
class UnsyncedChangesException implements Exception {
  const UnsyncedChangesException(this.count);
  final int count;

  @override
  String toString() => 'UnsyncedChangesException($count unsynced changes)';
}

/// Explicit sign out - clear database and log out.
///
/// Clearing the database deletes changes that have not been uploaded, so
/// unless [discardUnsyncedChanges] is true this throws
/// [UnsyncedChangesException] when any are queued.
///
/// The local database is cleared before the server is told: gotrue removes
/// the local session before its network call, so an offline sign out would
/// otherwise leave this user's data on the device.
/// How long the server gets to revoke the session; the local sign out
/// doesn't wait for it.
const Duration serverSignOutTimeout = Duration(seconds: 15);

Future<void> logout({required bool discardUnsyncedChanges}) async {
  if (!discardUnsyncedChanges) {
    final pending = await unsyncedChangeCount();
    if (pending > 0) throw UnsyncedChangesException(pending);
  }

  final userId = _connectedUserId;
  _connector = null;
  _connectedUserId = null;
  try {
    await db.disconnectAndClear();
  } catch (e) {
    // Still signed in, so sync must keep running: reconnect as this user
    // and report the failure
    log.severe('Clearing the local database failed; sync resumes', e);
    if (userId != null) await _connectAs(userId);
    rethrow;
  }

  try {
    await Supabase.instance.client.auth
        .signOut()
        .timeout(serverSignOutTimeout);
  } catch (e) {
    // gotrue has already removed the session on this device; only revoking
    // it on the server failed (typically offline or slow). The user is
    // signed out here, which is what was asked for.
    if (Supabase.instance.client.auth.currentSession == null) {
      log.warning('Signed out locally; server sign out failed', e);
      return;
    }
    // Still signed in: sync again (the data comes back from the server;
    // anything unsynced was discarded by choice) and report the failure
    if (userId != null) await _connectAs(userId);
    rethrow;
  }
}
