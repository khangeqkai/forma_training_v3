import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/powersync.dart';

void main() {
  LocalDatabaseOwnership decide({
    Set<String> owners = const {},
    bool hasSynced = false,
    bool connected = false,
  }) =>
      decideLocalDatabaseOwnership(
        userId: 'b',
        owners: owners,
        hasSynced: hasSynced,
        connectedAsThisUser: connected,
      );

  test('rows of another account are cleared', () {
    expect(decide(owners: {'a'}, hasSynced: true),
        LocalDatabaseOwnership.otherAccount);
    expect(decide(owners: {'a', 'b'}), LocalDatabaseOwnership.otherAccount);
  });

  test('a synced database with no rows has an unknown owner', () {
    expect(decide(hasSynced: true), LocalDatabaseOwnership.unknown);
  });

  test('own rows, or a database that never synced, are kept', () {
    expect(decide(owners: {'b'}, hasSynced: true), LocalDatabaseOwnership.keep);
    expect(decide(), LocalDatabaseOwnership.keep);
  });

  test('a running sync as this user is not cleared', () {
    expect(
        decide(hasSynced: true, connected: true), LocalDatabaseOwnership.keep);
  });
}
