import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/max_pull_test_entity.dart';
import 'max_pull_session_providers.dart';

part 'max_pull_test_providers.g.dart';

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
