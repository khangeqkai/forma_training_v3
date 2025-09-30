import 'dart:async';
import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import 'endurance_session_service.dart';
import 'endurance_operations_manager.dart';
import 'training_session_controller.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../train/presentation/providers/realtime_rep_breakdown_providers.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class TrainingEnduranceControllerService {
  final EnduranceSessionService _enduranceSessionService;
  final EnduranceOperationsManager _enduranceOpsManager;
  final TrainingSessionController _sessionController;
  final HighFrequencyDataCollectionService _hfDataService;

  TrainingEnduranceControllerService({
    required EnduranceSessionService enduranceSessionService,
    required EnduranceOperationsManager enduranceOpsManager,
    required TrainingSessionController sessionController,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _enduranceSessionService = enduranceSessionService,
       _enduranceOpsManager = enduranceOpsManager,
       _sessionController = sessionController,
       _hfDataService = hfDataService;

  /// Complete a rep in endurance training and update counters
  EnduranceRepResult completeEnduranceRep({
    required TrainingModeState state,
    required dynamic ref,
  }) {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') {
      return EnduranceRepResult(
        session: currentSession,
        newHand: state.selectedHand,
        shouldSetCompletionFlag: false,
      );
    }

    // CRITICAL: Capture rep numbers BEFORE operations manager increments them
    final currentSetNumber = state.selectedHand == HandSelection.left 
        ? currentSession.leftCurrentSet 
        : currentSession.rightCurrentSet;
    final currentRepNumber = state.selectedHand == HandSelection.left 
        ? currentSession.leftCurrentRep 
        : currentSession.rightCurrentRep;

    final result = _enduranceOpsManager.completeEnduranceRep(
      currentSession: currentSession,
      selectedHand: state.selectedHand,
      ref: ref,
    );

    // NEW: Real-time rep breakdown saving using actual event boundaries and preserved counters
    _saveRepBreakdownRealTime(
      currentSession: result.session,
      selectedHand: state.selectedHand,
      actualSetNumber: currentSetNumber,
      actualRepNumber: currentRepNumber,
      ref: ref,
    );

    return EnduranceRepResult(
      session: result.session,
      newHand: result.newHand,
      shouldSetCompletionFlag: result.shouldSetCompletionFlag,
    );
  }

  /// Skip current endurance rep or rest period based on context
  EnduranceSkipResult skipEnduranceRep({
    required TrainingModeState state,
    required dynamic ref,
  }) {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') {
      return EnduranceSkipResult(
        shouldTriggerSkip: false,
        isSkipInProgress: state.isSkipInProgress,
      );
    }

    final result = _enduranceOpsManager.skipEnduranceRep(
      currentSession: currentSession,
      selectedHand: state.selectedHand,
      isCurrentlySkipInProgress: state.isSkipInProgress,
      ref: ref,
    );

    return EnduranceSkipResult(
      shouldTriggerSkip: result.shouldTriggerSkip,
      isSkipInProgress: result.isSkipInProgress,
    );
  }

  /// Start timing for current rep (called when hold timer begins)
  TrainingSessionEntity? startRepTiming(TrainingModeState state) {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') {
      debugPrint('🕒 [RepTiming] Cannot start timing - session: ${currentSession?.sessionId}, type: ${state.trainingType}');
      return null;
    }

    final updatedSession = _enduranceSessionService.startRepTiming(currentSession);
    debugPrint('🕒 [RepTiming] Rep timing started at ${updatedSession.currentRepStartTime}');
    
    return updatedSession;
  }

  /// Skip endurance rep atomically (fail + complete in one operation)
  EnduranceRepResult skipEnduranceRepAtomic({
    required TrainingModeState state,
    required dynamic ref,
  }) {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') {
      return EnduranceRepResult(
        session: currentSession,
        newHand: state.selectedHand,
        shouldSetCompletionFlag: false,
      );
    }

    final result = _enduranceOpsManager.skipEnduranceRepAtomic(
      currentSession: currentSession,
      selectedHand: state.selectedHand,
      ref: ref,
    );

    return EnduranceRepResult(
      session: result.session,
      newHand: result.newHand,
      shouldSetCompletionFlag: result.shouldSetCompletionFlag,
    );
  }

  /// Mark current endurance rep as failed and move to next
  EnduranceRepResult failEnduranceRep({
    required TrainingModeState state,
    required dynamic ref,
  }) {
    final currentSession = state.currentSession;
    if (currentSession == null || state.trainingType != 'endurance') {
      return EnduranceRepResult(
        session: currentSession,
        newHand: state.selectedHand,
        shouldSetCompletionFlag: false,
      );
    }

    final result = _enduranceOpsManager.failEnduranceRep(
      currentSession: currentSession,
      selectedHand: state.selectedHand,
      ref: ref,
    );

    return EnduranceRepResult(
      session: result.session,
      newHand: result.newHand,
      shouldSetCompletionFlag: result.shouldSetCompletionFlag,
    );
  }

  /// Handle completion of endurance training
  TrainingSessionEntity? handleEnduranceTrainingCompletion({
    required TrainingModeState state,
  }) {
    debugPrint('🏁 [TrainingEnduranceService] handleEnduranceTrainingCompletion() called');
    debugPrint('🏁 [TrainingEnduranceService] Current state - isBackgroundPaused: ${state.isBackgroundPaused}, trainingType: ${state.trainingType}');
    
    // CRITICAL FIX: Don't complete training if we're in a background pause
    if (state.isBackgroundPaused) {
      debugPrint('🏁 [TrainingEnduranceService] SKIPPING completion during background pause - this prevents HF service reset and UI navigation');
      return null;
    }
    
    debugPrint('🏁 [TrainingEnduranceService] Endurance training completed - completing session');
    
    // Complete the session (sets endTime and status) but don't save automatically
    final currentSession = state.currentSession;
    if (currentSession != null && state.trainingType == 'endurance') {
      // Complete the session first (sets endTime and status)
      final completedSession = _sessionController.completeSession(currentSession);
      
      // No temporal data blob needed for endurance sessions (uses per-rep breakdown instead)
      debugPrint('🏁 [TrainingEnduranceService] Session completed, user will be navigated to save page');
      
      return completedSession;
    }
    
    debugPrint('🏁 [TrainingEnduranceService] Completion handler finished - waiting for user save decision');
    return null;
  }

  /// Check if current endurance training is completed
  bool isEnduranceTrainingCompleted({
    required TrainingModeState state,
    required dynamic ref,
  }) {
    final currentSession = state.currentSession;
    if (state.trainingType != 'endurance' || currentSession == null) {
      return false;
    }

    return _enduranceOpsManager.isEnduranceTrainingCompleted(
      currentSession: currentSession,
      ref: ref,
    );
  }

  /// Initialize event-based compression for training session
  void initializeEventBasedCompression(String trainingMode) {
    _hfDataService.initialize(trainingMode: trainingMode);
    debugPrint('🎯 [TrainingEnduranceService] Event-based compression initialized for $trainingMode');
  }

  /// Get high-frequency data service statistics for debugging
  Map<String, dynamic> getHfDataStatistics() {
    return _hfDataService.getStatistics();
  }
  
  /// Update endurance training phase for temporal data collection
  void updateEndurancePhase(String phase, String trainingType) {
    if (trainingType == 'endurance') {
      _hfDataService.updateEndurancePhase(phase);
    }
  }
  
  /// Add endurance rep start event
  void addEnduranceRepStartEvent(String trainingType) {
    if (trainingType == 'endurance') {
      debugPrint('🏁 [RepStart-Service] addEnduranceRepStartEvent called, calling startRepPullPhase()');
      _hfDataService.addEnduranceRepStart();
      // ✅ NEW: Start collecting rep data for simplified breakdown
      _hfDataService.startRepPullPhase();
      debugPrint('✅ [RepStart-Service] startRepPullPhase() called, isInPullPhase should now be TRUE');
    }
  }
  
  /// Add endurance rep success event
  void addEnduranceRepSuccessEvent(String trainingType) {
    if (trainingType == 'endurance') {
      debugPrint('🎯 [TrainingEnduranceService] addEnduranceRepSuccessEvent() called');
      _hfDataService.addEnduranceRepSuccess();
      // ✅ NEW: End collecting rep data for simplified breakdown
      _hfDataService.endRepPullPhase();
      // ✅ NOTE: resetCurrentRepData() moved to AFTER rep breakdown save in _saveRepBreakdownRealTime()
    }
  }
  
  /// Add endurance rep failed event
  void addEnduranceRepFailedEvent({
    required String trainingType,
    required TrainingModeState state,
    required dynamic ref,
  }) {
    if (trainingType == 'endurance') {
      // 🐛 FIX: Save meaningful rep data BEFORE resetting (if user pulled above 5kg then failed)
      final currentSession = state.currentSession;
      if (currentSession != null) {
        final repData = _hfDataService.getCurrentRepData();
        if (repData.hasMeaningfulData) {
          debugPrint('💾 [RepBreakdown] Failed rep has meaningful data (${repData.maxForce.toStringAsFixed(1)}kg ≥ 5kg) - saving before reset');
          
          // Use current rep/set counters to save the meaningful data
          final currentSetNumber = state.selectedHand == HandSelection.left 
              ? currentSession.leftCurrentSet 
              : currentSession.rightCurrentSet;
          final currentRepNumber = state.selectedHand == HandSelection.left 
              ? currentSession.leftCurrentRep 
              : currentSession.rightCurrentRep;
          
          // Save the meaningful rep data even though it failed
          _saveRepBreakdownRealTime(
            currentSession: currentSession,
            selectedHand: state.selectedHand,
            actualSetNumber: currentSetNumber,
            actualRepNumber: currentRepNumber,
            ref: ref,
          );
        } else {
          debugPrint('🗑️ [RepBreakdown] Failed rep has no meaningful data - not saving');
        }
      }
      
      _hfDataService.addEnduranceRepFailed();
      // Reset rep data after saving (if needed)
      _hfDataService.resetCurrentRepData();
    }
  }
  
  /// Add endurance rep skip event (during active pull/hold)
  void addEnduranceRepSkipEvent({
    required String trainingType,
    required TrainingModeState state,
    required dynamic ref,
  }) {
    if (trainingType == 'endurance') {
      // 🐛 FIX: Save meaningful rep data BEFORE resetting (if user pulled above 5kg then skipped)
      final currentSession = state.currentSession;
      if (currentSession != null) {
        final repData = _hfDataService.getCurrentRepData();
        if (repData.hasMeaningfulData) {
          debugPrint('💾 [RepBreakdown] Skipped rep has meaningful data (${repData.maxForce.toStringAsFixed(1)}kg ≥ 5kg) - saving before reset');
          
          // Use current rep/set counters to save the meaningful data
          final currentSetNumber = state.selectedHand == HandSelection.left 
              ? currentSession.leftCurrentSet 
              : currentSession.rightCurrentSet;
          final currentRepNumber = state.selectedHand == HandSelection.left 
              ? currentSession.leftCurrentRep 
              : currentSession.rightCurrentRep;
          
          // Save the meaningful rep data even though it was skipped
          _saveRepBreakdownRealTime(
            currentSession: currentSession,
            selectedHand: state.selectedHand,
            actualSetNumber: currentSetNumber,
            actualRepNumber: currentRepNumber,
            ref: ref,
          );
        } else {
          debugPrint('🗑️ [RepBreakdown] Skipped rep has no meaningful data - not saving');
        }
      }
      
      _hfDataService.addEnduranceRepSkip();
      // Reset rep data after saving (if needed)
      _hfDataService.resetCurrentRepData();
    }
  }
  
  /// Add endurance rep rest skip event (during "RH/LH IN X")
  void addEnduranceRepRestSkipEvent(String trainingType) {
    if (trainingType == 'endurance') {
      _hfDataService.addEnduranceRepRestSkip();
    }
  }
  
  /// Add endurance set rest skip event (during "REST X")
  void addEnduranceSetRestSkipEvent(String trainingType) {
    if (trainingType == 'endurance') {
      _hfDataService.addEnduranceSetRestSkip();
    }
  }

  /// Get compression preview without actually compressing
  Map<String, dynamic> getCompressionPreview() {
    return _hfDataService.previewCompressionStats();
  }

  /// Save rep breakdown data in real-time (simplified approach)
  Future<void> _saveRepBreakdownRealTime({
    required TrainingSessionEntity currentSession,
    required HandSelection selectedHand,
    required int actualSetNumber,
    required int actualRepNumber,
    required dynamic ref,
  }) async {
    debugPrint('💾 [RepBreakdown] _saveRepBreakdownRealTime called for ${selectedHand.name} hand, set $actualSetNumber, rep $actualRepNumber');
    try {
      final realTimeService = ref.read(realTimeRepBreakdownServiceProvider);

      // Get user ID for the breakdown
      final authState = ref.read(authControllerProvider);
      final userId = authState.user?.id;
      if (userId == null) {
        debugPrint('❌ [RepBreakdown] No user ID available for real-time breakdown');
        return;
      }

      // Get current rep data from HF service (simplified approach)
      final repData = _hfDataService.getCurrentRepData();

      debugPrint('🔍 [RepBreakdown] Got rep data for ${selectedHand.name}: ${repData.forceData.length} samples, max: ${repData.maxForce.toStringAsFixed(1)}kg, isInPullPhase: ${repData.isInPullPhase}');

      // Check if rep has meaningful data before saving (>= 5kg threshold)
      if (!repData.hasMeaningfulData) {
        debugPrint('⚠️ [RepBreakdown] ${selectedHand.name} rep has no meaningful data (max: ${repData.maxForce.toStringAsFixed(1)}kg < 5kg) - not saving');
        return;
      }
      
      // Save the rep breakdown with simplified data
      await realTimeService.saveCompletedRep(
        sessionId: currentSession.sessionId,
        userId: userId,
        hand: selectedHand,
        setNumber: actualSetNumber, // ✅ Use preserved pre-increment value
        repNumber: actualRepNumber, // ✅ Use preserved pre-increment value
        forceData: repData.forceData, // ✅ Simplified: just force values
        maxForce: repData.maxForce, // ✅ Pre-calculated max force
      );
      
      debugPrint('✅ [RepBreakdown] Saved ${selectedHand.name} set $actualSetNumber rep $actualRepNumber (${repData.forceData.length} samples, ${repData.maxForce.toStringAsFixed(1)}kg max)');

      // ✅ NEW: Reset rep data after successful save
      // BUT: Only reset if next rep hasn't already started (avoid race condition)
      final currentRepData = _hfDataService.getCurrentRepData();
      if (!currentRepData.isInPullPhase) {
        _hfDataService.resetCurrentRepData();
        debugPrint('🧹 [RepBreakdown] RepData reset after save (next rep not started yet)');
      } else {
        debugPrint('⚠️ [RepBreakdown] Skipping reset - next rep already started collecting data!');
      }
    } catch (e) {
      debugPrint('❌ [RepBreakdown] Save failed: $e');
      // Reset rep data even if save failed, but check if next rep started
      final currentRepData = _hfDataService.getCurrentRepData();
      if (!currentRepData.isInPullPhase) {
        _hfDataService.resetCurrentRepData();
      }
      // Don't throw - rep completion should continue even if breakdown save fails
    }
  }
}

class EnduranceRepResult {
  final TrainingSessionEntity? session;
  final HandSelection newHand;
  final bool shouldSetCompletionFlag;

  EnduranceRepResult({
    required this.session,
    required this.newHand,
    required this.shouldSetCompletionFlag,
  });
}

class EnduranceSkipResult {
  final bool shouldTriggerSkip;
  final bool isSkipInProgress;

  EnduranceSkipResult({
    required this.shouldTriggerSkip,
    required this.isSkipInProgress,
  });
}