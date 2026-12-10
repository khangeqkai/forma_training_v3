// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'first_sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$firstSyncHash() => r'48e3757002bd1f3285da793c7dcd4d0404a853ae';

/// Whether this device has received the user's data at least once
/// (PowerSync's `hasSynced`, loaded when the database opens and updated as
/// it syncs). Before that, repositories answer "not synced yet"
/// ([LocalSyncStatus]); anything that can get that answer watches this, so
/// it loads again the moment the data has arrived.
///
/// Copied from [FirstSync].
@ProviderFor(FirstSync)
final firstSyncProvider = NotifierProvider<FirstSync, bool>.internal(
  FirstSync.new,
  name: r'firstSyncProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$firstSyncHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$FirstSync = Notifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
