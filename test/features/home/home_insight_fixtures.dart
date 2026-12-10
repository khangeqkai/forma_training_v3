import 'package:forma_training/features/analytics/domain/entities/session_performance_entity.dart';
import 'package:forma_training/features/analytics/domain/services/rep_hand_resolver.dart';

/// A session performance with just the fields the Home cards read.
SessionPerformanceEntity performance({
  String id = 's1',
  String? profileId = 'p1',
  String profileName = 'Endurance',
  String? deviceId = 'd1',
  required DateTime completedAt,
  String rating = 'moderate',
  double onTargetPct = 90,
  double leftSeconds = 60,
  double rightSeconds = 60,
  int failedReps = 0,
  String plan = 'percentMaxPull|left:30:40.0',
}) {
  final failed = [
    for (var i = 0; i < failedReps; i++)
      RepPerformance(
        setNumber: 1,
        repNumber: i + 1,
        hand: TrainingHand.left,
        avgForceKg: 20,
        durationSeconds: 7,
        timeAboveTargetSeconds: 1,
        outcome: 'failed_low_force',
      ),
  ];
  return SessionPerformanceEntity(
    sessionId: id,
    profileId: profileId,
    profileName: profileName,
    deviceId: deviceId,
    completedAt: completedAt,
    rating: rating,
    onTargetPct: onTargetPct,
    left: HandPerformance(
      avgForceKg: 30,
      repsDone: 3,
      repsPlanned: 3,
      failedReps: failed,
      secondsUnderLoad: leftSeconds,
    ),
    right: HandPerformance(
      avgForceKg: 30,
      repsDone: 3,
      repsPlanned: 3,
      failedReps: const [],
      secondsUnderLoad: rightSeconds,
    ),
    sets: [SetPerformance(setNumber: 1, reps: failed)],
    restBetweenSetsSeconds: null,
    planSignature: plan,
  );
}
