import '../../powersync.dart';
import '../errors/failures.dart';

/// Whether this device has received the user's data from the server at
/// least once. PowerSync records it in the local database, so it holds
/// across restarts.
///
/// PowerSync is the only thing that fills the synced tables. Before the
/// first sync an empty table means "not downloaded yet", not "none", so
/// repositories report [notSyncedYet] instead of an empty answer.
class LocalSyncStatus {
  const LocalSyncStatus();

  bool get hasSynced => db.currentStatus.hasSynced == true;

  static const notSyncedYet = DatabaseFailure(
    'Your data has not finished downloading yet. Connect to the internet '
        'and try again.',
    'not_synced_yet',
  );

  /// Whether [error] is [notSyncedYet]: the failure itself, or the text a
  /// controller kept of it (its message, or its toString with the message).
  static bool isNotSyncedYet(Object? error) => switch (error) {
        Failure(:final code) => code == notSyncedYet.code,
        String text => text.contains(notSyncedYet.message),
        _ => false,
      };
}
