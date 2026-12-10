import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../powersync.dart';

part 'first_sync_provider.g.dart';

/// Whether this device has received the user's data at least once
/// (PowerSync's `hasSynced`, loaded when the database opens and updated as
/// it syncs). Before that, repositories answer "not synced yet"
/// ([LocalSyncStatus]); anything that can get that answer watches this, so
/// it loads again the moment the data has arrived.
@Riverpod(keepAlive: true)
class FirstSync extends _$FirstSync {
  @override
  bool build() {
    final subscription = db.statusStream
        .map((status) => status.hasSynced == true)
        .distinct()
        .listen((synced) => state = synced);
    ref.onDispose(subscription.cancel);
    return db.currentStatus.hasSynced == true;
  }
}

/// For controllers loaded by an explicit call: runs [reload] when the
/// first sync completes, so a "not synced yet" answer is replaced by data.
void reloadAfterFirstSync(Ref ref, void Function() reload) {
  ref.listen<bool>(firstSyncProvider, (previous, synced) {
    if (previous == false && synced) reload();
  });
}
