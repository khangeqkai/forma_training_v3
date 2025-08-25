import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/training_session_entity.dart';
import 'endurance_session_service.dart';
import 'endurance_skip_service.dart';
import '../../../train/presentation/controllers/endurance_profile_controller.dart';
import '../../../train/presentation/providers/max_pull_data_provider.dart';

/// Consolidated service for all endurance training operations
class EnduranceOperationsManager {
  final EnduranceSessionService _enduranceSessionService;
  final EnduranceSkipService _enduranceSkipService;
  
  EnduranceOperationsManager({
    required EnduranceSessionService enduranceSessionService,
    required EnduranceSkipService enduranceSkipService,
  }) : _enduranceSessionService = enduranceSessionService,
       _enduranceSkipService = enduranceSkipService;

  /// Complete a rep in endurance training and update counters
  ({
    TrainingSessionEntity session,
    HandSelection newHand,
    bool isCompleted,
    bool shouldSetCompletionFlag,
  }) completeEnduranceRep({
    required TrainingSessionEntity currentSession,
    required HandSelection selectedHand,
    required Ref ref,
  }) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    if (selectedProfile == null) {
      return (
        session: currentSession,
        newHand: selectedHand,
        isCompleted: false,
        shouldSetCompletionFlag: false,
      );
    }

    debugPrint('🎯 [EnduranceOps] Completing endurance rep...');
    debugPrint('  - Current hand: $selectedHand');

    // Get max pull statistics from provider - use device-specific stats if preferred device is set
    final maxPullStatsAsync = selectedProfile.preferredDeviceId != null
        ? ref.read(maxPullStatisticsByDeviceProvider(selectedProfile.preferredDeviceId!))
        : ref.read(maxPullStatisticsProvider());

    // Handle async max pull stats and complete rep with data collection
    return maxPullStatsAsync.when(
      data: (maxPullStats) {
        final result = _enduranceSessionService.completeEnduranceRepWithDataCollection(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
          maxPullStats: maxPullStats, // Real max pull statistics!
          isCompleted: true, // This is a successful rep completion
        );

        debugPrint('🎯 [EnduranceOps] Rep completed with max pull stats, result:');
        debugPrint('  - New hand: ${result.newHand}');
        debugPrint('  - Is completed: ${result.isCompleted}');

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
      loading: () {
        debugPrint('⏳ [EnduranceOps] Max pull stats loading - completing rep without data collection');
        // Fallback to basic completion without data collection while loading
        final result = _enduranceSessionService.completeEnduranceRep(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
        );

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
      error: (error, stackTrace) {
        debugPrint('❌ [EnduranceOps] Max pull stats error: $error - completing rep without data collection');
        // Fallback to basic completion without data collection on error
        final result = _enduranceSessionService.completeEnduranceRep(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
        );

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
    );
  }

  /// Skip current endurance rep or rest period based on context
  ({
    bool shouldTriggerSkip,
    bool isSkipInProgress,
  }) skipEnduranceRep({
    required TrainingSessionEntity currentSession,
    required HandSelection selectedHand,
    required bool isCurrentlySkipInProgress,
    required Ref ref,
  }) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    if (selectedProfile == null) {
      return (shouldTriggerSkip: false, isSkipInProgress: false);
    }

    // Prevent double-skip during grace period or automatic transitions
    if (isCurrentlySkipInProgress) {
      debugPrint('⏩ [EnduranceOps] Skip already in progress, ignoring...');
      return (shouldTriggerSkip: false, isSkipInProgress: true);
    }

    debugPrint('⏩ [EnduranceOps] Skip triggered during endurance training...');
    debugPrint('  - Current hand: $selectedHand');

    // The UI will determine the skip behavior based on current state:
    // - During rest between reps: skip the entire rep (fail + progress)
    // - During rest between sets: skip only the rest (just progress)
    // - During hold/pull/down: skip the rep (fail + progress)

    return (shouldTriggerSkip: true, isSkipInProgress: true);
  }

  /// Skip endurance rep atomically (fail + complete in one operation)
  ({
    TrainingSessionEntity session,
    HandSelection newHand,
    bool isCompleted,
    bool shouldSetCompletionFlag,
  }) skipEnduranceRepAtomic({
    required TrainingSessionEntity currentSession,
    required HandSelection selectedHand,
    required Ref ref,
  }) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    if (selectedProfile == null) {
      return (
        session: currentSession,
        newHand: selectedHand,
        isCompleted: false,
        shouldSetCompletionFlag: false,
      );
    }

    debugPrint('⏩ [EnduranceOps] Atomic skip triggered...');
    debugPrint('  - Current hand: $selectedHand');

    // Get max pull statistics from provider - use device-specific stats if preferred device is set
    final maxPullStatsAsync = selectedProfile.preferredDeviceId != null
        ? ref.read(maxPullStatisticsByDeviceProvider(selectedProfile.preferredDeviceId!))
        : ref.read(maxPullStatisticsProvider());

    // Handle async max pull stats and perform atomic skip with data collection
    return maxPullStatsAsync.when(
      data: (maxPullStats) {
        final result = _enduranceSkipService.skipEnduranceRepAtomic(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
          maxPullStats: maxPullStats, // Real max pull statistics!
        );

        debugPrint('⏩ [EnduranceOps] Atomic skip completed with max pull stats:');
        debugPrint('  - New hand: ${result.newHand}');
        debugPrint('  - Is completed: ${result.isCompleted}');

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
      loading: () {
        debugPrint('⏳ [EnduranceOps] Max pull stats loading - atomic skip without data collection');
        // Fallback to skip without data collection while loading
        final result = _enduranceSkipService.skipEnduranceRepAtomic(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
          maxPullStats: null, // No stats available while loading
        );

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
      error: (error, stackTrace) {
        debugPrint('❌ [EnduranceOps] Max pull stats error: $error - atomic skip without data collection');
        // Fallback to skip without data collection on error
        final result = _enduranceSkipService.skipEnduranceRepAtomic(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
          maxPullStats: null, // No stats available on error
        );

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
    );
  }

  /// Mark current endurance rep as failed and move to next
  ({
    TrainingSessionEntity session,
    HandSelection newHand,
    bool isCompleted,
    bool shouldSetCompletionFlag,
  }) failEnduranceRep({
    required TrainingSessionEntity currentSession,
    required HandSelection selectedHand,
    required Ref ref,
  }) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    if (selectedProfile == null) {
      return (
        session: currentSession,
        newHand: selectedHand,
        isCompleted: false,
        shouldSetCompletionFlag: false,
      );
    }

    debugPrint('❌ [EnduranceOps] Marking endurance rep as failed...');
    debugPrint('  - Current hand: $selectedHand');

    // Get max pull statistics from provider - use device-specific stats if preferred device is set
    final maxPullStatsAsync = selectedProfile.preferredDeviceId != null
        ? ref.read(maxPullStatisticsByDeviceProvider(selectedProfile.preferredDeviceId!))
        : ref.read(maxPullStatisticsProvider());

    // Handle async max pull stats and fail rep with data collection
    return maxPullStatsAsync.when(
      data: (maxPullStats) {
        final result = _enduranceSessionService.failCurrentRepWithDataCollection(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
          maxPullStats: maxPullStats, // Real max pull statistics!
        );

        final failedReps = selectedHand == HandSelection.left 
            ? result.session.leftFailedReps 
            : result.session.rightFailedReps;

        debugPrint('❌ [EnduranceOps] Rep marked as failed with max pull stats:');
        debugPrint('  - Total failed reps: $failedReps');
        debugPrint('  - New hand: ${result.newHand}');
        debugPrint('  - Is completed: ${result.isCompleted}');

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
      loading: () {
        debugPrint('⏳ [EnduranceOps] Max pull stats loading - failing rep without data collection');
        // Fallback to basic failure without data collection while loading
        final result = _enduranceSessionService.failCurrentRep(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
        );

        final failedReps = selectedHand == HandSelection.left 
            ? result.session.leftFailedReps 
            : result.session.rightFailedReps;

        debugPrint('❌ [EnduranceOps] Rep marked as failed (loading):');
        debugPrint('  - Total failed reps: $failedReps');

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
      error: (error, stackTrace) {
        debugPrint('❌ [EnduranceOps] Max pull stats error: $error - failing rep without data collection');
        // Fallback to basic failure without data collection on error
        final result = _enduranceSessionService.failCurrentRep(
          session: currentSession,
          profile: selectedProfile,
          currentHand: selectedHand,
        );

        final failedReps = selectedHand == HandSelection.left 
            ? result.session.leftFailedReps 
            : result.session.rightFailedReps;

        debugPrint('❌ [EnduranceOps] Rep marked as failed (error):');
        debugPrint('  - Total failed reps: $failedReps');

        return (
          session: result.session,
          newHand: result.newHand,
          isCompleted: result.isCompleted,
          shouldSetCompletionFlag: result.isCompleted,
        );
      },
    );
  }

  /// Check if current endurance training is completed
  bool isEnduranceTrainingCompleted({
    required TrainingSessionEntity currentSession,
    required Ref ref,
  }) {
    final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
    final selectedProfile = enduranceProfileState.selectedProfile;
    if (selectedProfile == null) return false;

    return _enduranceSessionService.isEnduranceTrainingCompleted(
      session: currentSession,
      profile: selectedProfile,
    );
  }
}