import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/failures.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/max_pull_test_entity.dart';
import '../../domain/services/max_pull_freshness_service.dart';
import 'max_pull_session_providers.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'max_pull_test_providers.g.dart';

/// All of the device's max pull tests, read through the same repository call
/// as `maxPullStatisticsByDeviceProvider`, so both see the same tests.
@riverpod
Future<List<MaxPullTestEntity>> maxPullTestsByDevice(
    Ref ref, String deviceId) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    throw const NetworkFailure(
      'No authenticated user. Please sign in to load max pull data.',
      'no_authenticated_user_error',
    );
  }
  final result = await ref
      .watch(maxPullSessionRepositoryProvider)
      .getMaxPullSessionsByDevice(user.id, deviceId);
  return result.fold(
    (failure) => throw failure,
    (sessions) => sessions.map(MaxPullTestEntity.fromSession).toList(),
  );
}

/// The device's max pull tests from the local database, newest first,
/// updated whenever one is saved, edited or deleted.
@riverpod
Stream<List<MaxPullTestEntity>> watchMaxPullTestsByDevice(
    Ref ref, String deviceId) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const []);
  return ref
      .watch(maxPullSessionRepositoryProvider)
      .watchMaxPullTestsByDevice(user.id, deviceId);
}

@riverpod
MaxPullFreshnessService maxPullFreshnessService(Ref ref) {
  return const MaxPullFreshnessService();
}
