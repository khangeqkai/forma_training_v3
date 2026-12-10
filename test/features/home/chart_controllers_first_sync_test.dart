import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/providers/first_sync_provider.dart';
import 'package:forma_training/features/auth/presentation/providers/auth_providers.dart';
import 'package:forma_training/features/home/presentation/controllers/best_max_pull_controller.dart';
import 'package:forma_training/features/home/presentation/controllers/device_usage_chart_controller.dart';
import 'package:forma_training/features/home/presentation/controllers/max_pull_chart_controller.dart';
import 'package:forma_training/features/home/presentation/controllers/session_rating_chart_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFirstSync extends FirstSync {
  @override
  bool build() => false;

  void finish() => state = true;
}

/// Riverpod builds a notifier again on the same instance when a watched
/// provider changes; the home charts watch the first sync.
void main() {
  test('the home chart controllers survive the first sync finishing',
      () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(overrides: [
      firstSyncProvider.overrideWith(_FakeFirstSync.new),
      currentUserProvider.overrideWithValue(null),
    ]);
    addTearDown(container.dispose);

    container.listen(maxPullChartControllerProvider, (_, __) {});
    container.listen(deviceUsageChartControllerProvider, (_, __) {});
    container.listen(sessionRatingChartControllerProvider, (_, __) {});
    container.listen(bestMaxPullControllerProvider, (_, __) {});
    await Future<void>.delayed(Duration.zero);

    (container.read(firstSyncProvider.notifier) as _FakeFirstSync).finish();
    await Future<void>.delayed(Duration.zero);

    expect(() => container.read(maxPullChartControllerProvider),
        returnsNormally);
    expect(() => container.read(deviceUsageChartControllerProvider),
        returnsNormally);
    expect(() => container.read(sessionRatingChartControllerProvider),
        returnsNormally);
    expect(() => container.read(bestMaxPullControllerProvider),
        returnsNormally);
  });
}
