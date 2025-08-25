import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import '../../../train/domain/entities/endurance_profile_entity.dart';
import '../../../train/domain/services/max_pull_statistics_service.dart';
import 'endurance_session_service.dart';

/// Service for handling endurance training skip operations
class EnduranceSkipService {
  final EnduranceSessionService _enduranceSessionService = EnduranceSessionService();

  /// Skip endurance rep atomically (fail + complete in one operation)
  EnduranceSkipResult skipEnduranceRepAtomic({
    required TrainingSessionEntity session,
    required EnduranceProfileEntity profile,
    required HandSelection currentHand,
    MaxPullStatistics? maxPullStats,
  }) {
    debugPrint('⏩ [EnduranceSkipService] Atomic skip - fail and progress rep...');
    debugPrint('  - Current hand: $currentHand');

    // First, mark the rep as failed to increment failed counter (with data collection)
    final failResult = _enduranceSessionService.failCurrentRepWithDataCollection(
      session: session,
      profile: profile,
      currentHand: currentHand,
      maxPullStats: maxPullStats, // Real max pull statistics passed from caller
    );

    // Then progress to the next rep using the failed session
    final completeResult = _enduranceSessionService.completeEnduranceRep(
      session: failResult.session,
      profile: profile,
      currentHand: currentHand,
    );

    final failedReps = currentHand == HandSelection.left 
        ? completeResult.session.leftFailedReps 
        : completeResult.session.rightFailedReps;

    debugPrint('⏩ [EnduranceSkipService] Atomic skip completed:');
    debugPrint('  - Failed reps: $failedReps');
    debugPrint('  - New hand: ${completeResult.newHand}');
    debugPrint('  - Is completed: ${completeResult.isCompleted}');

    return EnduranceSkipResult(
      session: completeResult.session,
      newHand: completeResult.newHand,
      isCompleted: completeResult.isCompleted,
      failedReps: failedReps,
    );
  }

  /// Check if endurance training is completed after skip
  bool isTrainingCompleted({
    required TrainingSessionEntity session,
    required EnduranceProfileEntity profile,
  }) {
    return _enduranceSessionService.isEnduranceTrainingCompleted(
      session: session,
      profile: profile,
    );
  }
}

/// Result class for endurance skip operations
class EnduranceSkipResult {
  final TrainingSessionEntity session;
  final HandSelection newHand;
  final bool isCompleted;
  final int failedReps;

  const EnduranceSkipResult({
    required this.session,
    required this.newHand,
    required this.isCompleted,
    required this.failedReps,
  });
}