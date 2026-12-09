import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../add/presentation/pages/benchmarks_page.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/entities/training_profile_entity.dart';
import '../../domain/services/max_pull_freshness_service.dart';
import '../../domain/services/max_pull_statistics_service.dart';
import '../providers/max_pull_test_providers.dart';
import 'max_pull_freshness_dialog.dart';

/// What the athlete decided about the max behind a "% of max pull" workout.
enum MaxPullFreshnessOutcome {
  /// Start training.
  start,

  /// Don't start (dismissed, or went to test their max first).
  stop,

  /// The tests could not be read, so the check could not be made.
  loadFailed,
}

/// Checks how current the max behind the targets is, and asks the athlete
/// when it is old or no longer reached. [stats] is what the session's
/// targets will use; the check reads the same tests, and a mismatch is
/// reported as [MaxPullFreshnessOutcome.loadFailed].
Future<MaxPullFreshnessOutcome> checkMaxPullFreshness({
  required BuildContext context,
  required WidgetRef ref,
  required TrainingProfileEntity profile,
  required MaxPullStatistics stats,
  required String deviceName,
}) async {
  final MaxPullFreshness freshness;
  try {
    final tests = await ref.read(
      maxPullTestsByDeviceProvider(profile.deviceId).future,
    );
    freshness = ref.read(maxPullFreshnessServiceProvider).evaluate(
          tests: tests,
          stats: stats,
          now: DateTime.now(),
        );
  } catch (e) {
    debugPrint('Failed to check how recent the max pull is: $e');
    return MaxPullFreshnessOutcome.loadFailed;
  }
  if (!freshness.shouldWarn) return MaxPullFreshnessOutcome.start;
  if (!context.mounted) return MaxPullFreshnessOutcome.stop;

  final choice = await showDialog<MaxPullFreshnessChoice>(
    context: context,
    builder: (context) => MaxPullFreshnessDialog(
      freshness: freshness,
      deviceName: deviceName,
      loadPct: uniformWorkLoad(profile),
      isMetric: ref.read(profileControllerProvider).isMetricUnits,
    ),
  );
  if (choice == MaxPullFreshnessChoice.testFirst && context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BenchmarksPage(highlightMaxPull: true),
      ),
    );
  }
  return choice == MaxPullFreshnessChoice.train
      ? MaxPullFreshnessOutcome.start
      : MaxPullFreshnessOutcome.stop;
}
