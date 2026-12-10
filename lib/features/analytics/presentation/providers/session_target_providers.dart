import '../../../../core/errors/failures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../train/domain/entities/repetition_entity.dart';
import '../../../train/domain/services/target_load_resolver.dart';
import '../../../train/presentation/providers/max_pull_session_providers.dart';
import '../../domain/entities/training_session_analytics_entity.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'session_target_providers.g.dart';

/// The maxes a recorded session's percent targets were taken of.
///
/// "% of max pull": the device maxes saved with the session.
/// "% of today's max pull": the session stores none, so they are worked out
/// again from the max pulls on that device earlier the same day.
/// Null in manual mode.
@riverpod
Future<HandMaxes?> sessionTargetMaxes(
    Ref ref, TrainingSessionAnalyticsEntity session) async {
  // Loads again once the first sync has brought the data
  ref.watch(firstSyncProvider);
  final mode =
      TargetPowerMode.fromJson(session.trainingProfileSnapshot.targetPowerMode);
  final device = session.deviceSnapshot;
  switch (mode) {
    case TargetPowerMode.manual:
      return null;
    case TargetPowerMode.percentMaxPull:
      return HandMaxes(left: device?.maxLeftKg, right: device?.maxRightKg);
    case TargetPowerMode.percentTodaysMaxPull:
      if (device == null) return const HandMaxes();
      final start = session.startedAt;
      final dayStart = DateTime(start.year, start.month, start.day);
      final result = await ref
          .read(maxPullSessionRepositoryProvider)
          .getMaxPullSessionsByDeviceAndDateRange(
              session.userId, device.deviceId, dayStart, start);
      final maxPulls = result.fold((failure) => throw failure, (s) => s);
      double? best(Iterable<double> values) {
        final tested = values.where((v) => v > 0);
        return tested.isEmpty ? null : tested.reduce((a, b) => a > b ? a : b);
      }

      return HandMaxes(
        left: best(maxPulls.map((s) => s.maxPullLeft)),
        right: best(maxPulls.map((s) => s.maxPullRight)),
      );
  }
}

/// A planned rep's target as analytics can show it.
sealed class RepTarget {
  const RepTarget();
}

/// The target in kg.
class RepTargetKg extends RepTarget {
  const RepTargetKg(this.kg);
  final double kg;
}

/// The rep has no target (a rest, or no load planned).
class RepTargetNone extends RepTarget {
  const RepTargetNone();
}

/// The maxes are still loading.
class RepTargetLoading extends RepTarget {
  const RepTargetLoading();
}

/// The target can't be worked out; [reason] says why.
class RepTargetUnavailable extends RepTarget {
  const RepTargetUnavailable(this.reason);
  final String reason;
}

/// The target of [planned] in [session], watched so it updates when the
/// maxes load.
RepTarget watchRepTarget(
  WidgetRef ref,
  TrainingSessionAnalyticsEntity session,
  RepSnapshot? planned,
) {
  final load = planned?.targetLoad;
  if (planned == null || load == null || planned.type == 'rest') {
    return const RepTargetNone();
  }
  return ref.watch(sessionTargetMaxesProvider(session)).when(
        loading: () => const RepTargetLoading(),
        error: (error, _) => RepTargetUnavailable(
            error is Failure ? error.message : '$error'),
        data: (maxes) {
          try {
            return RepTargetKg(TargetLoadResolver.toKg(
              mode: TargetPowerMode.fromJson(
                  session.trainingProfileSnapshot.targetPowerMode),
              targetLoad: load,
              hand: RepetitionType.fromJson(planned.type),
              maxes: maxes,
            ));
          } on TargetMaxMissing catch (e) {
            return RepTargetUnavailable(e.message);
          }
        },
      );
}
