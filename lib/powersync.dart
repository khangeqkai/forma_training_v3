// This file performs setup of the PowerSync database
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';
import 'package:forma_training/migrations/fts_setup.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:forma_training/core/services/logger_service.dart';

import './app_config.dart';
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

/// Use Supabase for authentication and data upload.
class SupabaseConnector extends PowerSyncBackendConnector {
  Future<void>? _refreshFuture;

  SupabaseConnector();

  /// Get a Supabase token to authenticate against the PowerSync instance.
  @override
  Future<PowerSyncCredentials?> fetchCredentials() async {
    LoggerService.debug('SupabaseConnector: Fetching PowerSync credentials');
    
    // Wait for pending session refresh if any
    await _refreshFuture;

    // Use Supabase token for PowerSync
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      LoggerService.warning('SupabaseConnector: No authenticated user session found');
      return null;
    }

    final user = session.user;
    LoggerService.info('SupabaseConnector: Fetching credentials for user ${user.id}');

    // Use the access token to authenticate against PowerSync
    final token = session.accessToken;

    // userId and expiresAt are for debugging purposes only
    final userId = user.id;
    final expiresAt = session.expiresAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(session.expiresAt! * 1000);
        
    LoggerService.debug('SupabaseConnector: PowerSync credentials created successfully');
    return PowerSyncCredentials(
        endpoint: AppConfig.powersyncUrl,
        token: token,
        userId: userId,
        expiresAt: expiresAt);
  }

  @override
  void invalidateCredentials() {
    LoggerService.warning('SupabaseConnector: Credentials invalidated, triggering session refresh');
    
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
          LoggerService.info('SupabaseConnector: Session refresh completed successfully');
          return null;
        }, onError: (error) {
          LoggerService.error('SupabaseConnector: Session refresh failed', error);
          return null;
        });
  }

  // Upload pending changes to Supabase.
  @override
  Future<void> uploadData(PowerSyncDatabase database) async {
    LoggerService.debug('SupabaseConnector: Starting data upload to Supabase');
    
    // This function is called whenever there is data to upload, whether the
    // device is online or offline.
    // If this call throws an error, it is retried periodically.
    final transaction = await database.getNextCrudTransaction();
    if (transaction == null) {
      LoggerService.debug('SupabaseConnector: No pending transactions to upload');
      return;
    }

    LoggerService.info('SupabaseConnector: Uploading ${transaction.crud.length} operations');
    final rest = Supabase.instance.client.rest;
    CrudEntry? lastOp;
    try {
      // Note: If transactional consistency is important, use database functions
      // or edge functions to process the entire transaction in a single call.
      for (var op in transaction.crud) {
        lastOp = op;
        LoggerService.debug('SupabaseConnector: Processing ${op.op} operation on ${op.table} for id ${op.id}');

        final table = rest.from(op.table);
        if (op.op == UpdateType.put) {
          var data = Map<String, dynamic>.of(op.opData!);
          data['id'] = op.id;
          await table.upsert(data);
        } else if (op.op == UpdateType.patch) {
          await table.update(op.opData!).eq('id', op.id);
        } else if (op.op == UpdateType.delete) {
          await table.delete().eq('id', op.id);
        }
      }

      // All operations successful.
      LoggerService.info('SupabaseConnector: All operations uploaded successfully');
      await transaction.complete();
    } on PostgrestException catch (e) {
      if (e.code != null &&
          fatalResponseCodes.any((re) => re.hasMatch(e.code!))) {
        /// Instead of blocking the queue with these errors,
        /// discard the (rest of the) transaction.
        ///
        /// Note that these errors typically indicate a bug in the application.
        /// If protecting against data loss is important, save the failing records
        /// elsewhere instead of discarding, and/or notify the user.
        LoggerService.error('SupabaseConnector: Fatal data upload error - discarding transaction', e);
        log.severe('Data upload error - discarding $lastOp', e);
        await transaction.complete();
      } else {
        LoggerService.error('SupabaseConnector: Retryable data upload error occurred', e);
        // Error may be retryable - e.g. network error or temporary server error.
        // Throwing an error here causes this call to be retried after a delay.
        rethrow;
      }
    }
  }
}

/// Global reference to the database
late final PowerSyncDatabase db;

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
  LoggerService.info('openDatabase: Initializing PowerSync database');
  
  // Open the local database
  db = PowerSyncDatabase(
      schema: schema, path: await getDatabasePath(), logger: attachedLogger);
  await db.initialize();
  LoggerService.info('openDatabase: PowerSync database initialized successfully');

  LoggerService.info('openDatabase: Loading Supabase configuration');
  await loadSupabase();

  SupabaseConnector? currentConnector;

  if (isLoggedIn()) {
    LoggerService.info('openDatabase: User already logged in, connecting to PowerSync');
    // If the user is already logged in, connect immediately.
    // Otherwise, connect once logged in.
    currentConnector = SupabaseConnector();
    db.connect(connector: currentConnector);
  } else {
    LoggerService.info('openDatabase: No user logged in, waiting for authentication');
  }

  Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
    final AuthChangeEvent event = data.event;
    LoggerService.info('openDatabase: Auth state changed - $event');
    
    if (event == AuthChangeEvent.signedIn) {
      LoggerService.info('openDatabase: User signed in, connecting to PowerSync');
      // Connect to PowerSync when the user is signed in
      currentConnector = SupabaseConnector();
      db.connect(connector: currentConnector!);
    } else if (event == AuthChangeEvent.signedOut) {
      LoggerService.info('openDatabase: User signed out, disconnecting from PowerSync');
      // Implicit sign out - disconnect, but don't delete data
      currentConnector = null;
      await db.disconnect();
    } else if (event == AuthChangeEvent.tokenRefreshed) {
      LoggerService.debug('openDatabase: Token refreshed, updating PowerSync credentials');
      // Supabase token refreshed - trigger token refresh for PowerSync.
      currentConnector?.prefetchCredentials();
    }
  });

  LoggerService.info('openDatabase: Configuring Full-Text Search');
  // Demo using SQLite Full-Text Search with PowerSync.
  // See https://docs.powersync.com/usage-examples/full-text-search for more details
  await configureFts(db);
  LoggerService.info('openDatabase: Database setup completed successfully');
}

/// Force reset the local PowerSync database to pick up schema changes
Future<void> resetDatabase() async {
  LoggerService.info('resetDatabase: Resetting PowerSync database for schema changes');
  
  try {
    // Disconnect from PowerSync but keep user logged in
    await db.disconnect();
    
    // Clear the local database to force schema recreation
    await db.disconnectAndClear();
    
    // Reinitialize with new schema
    await db.initialize();
    
    // Reconnect if user is still logged in
    if (isLoggedIn()) {
      final connector = SupabaseConnector();
      db.connect(connector: connector);
    }
    
    LoggerService.info('resetDatabase: Database reset completed successfully');
  } catch (e, stackTrace) {
    LoggerService.error('resetDatabase: Error during database reset', e, stackTrace);
    rethrow;
  }
}

/// Explicit sign out - clear database and log out.
Future<void> logout() async {
  LoggerService.info('logout: Starting explicit logout process');
  
  try {
    LoggerService.info('logout: Signing out from Supabase');
    await Supabase.instance.client.auth.signOut();
    
    LoggerService.info('logout: Disconnecting and clearing PowerSync database');
    await db.disconnectAndClear();
    
    LoggerService.info('logout: Logout completed successfully');
  } catch (e, stackTrace) {
    LoggerService.error('logout: Error during logout process', e, stackTrace);
    rethrow;
  }
}
