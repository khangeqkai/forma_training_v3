import 'package:flutter/foundation.dart';
import '../entities/training_session_entity.dart';
import 'training_ble_manager.dart';
import 'training_session_controller.dart';
import 'training_ui_manager.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';

class TrainingLifecycleManagerService {
  final TrainingBleManager _bleManager;
  final TrainingSessionController _sessionController;
  final TrainingUiManager _uiManager;
  final HighFrequencyDataCollectionService _hfDataService;

  TrainingLifecycleManagerService({
    required TrainingBleManager bleManager,
    required TrainingSessionController sessionController,
    required TrainingUiManager uiManager,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _bleManager = bleManager,
       _sessionController = sessionController,
       _uiManager = uiManager,
       _hfDataService = hfDataService;

  /// Stop training mode and complete session
  Future<TrainingLifecycleResult> stopTrainingMode({
    required TrainingModeState state,
    required dynamic ref,
    bool force = false,
  }) async {
    debugPrint('🛑 [TrainingLifecycleManagerService] stopTrainingMode() called - force: $force, isTrainingActive: ${state.isTrainingActive}, isStopping: ${state.isStopping}, isBackgroundPaused: ${state.isBackgroundPaused}');
    
    if (!force && (!state.isTrainingActive || state.isStopping)) {
      // Even if state says not active, try to send stop command as a safety measure
      try {
        await _bleManager.sendStopCommand();
      } catch (e) {
        // Handle error silently
      }
      return TrainingLifecycleResult(
        updatedState: state,
        shouldReturn: true,
      );
    }

    try {
      TrainingModeState updatedState = state.copyWith(isStopping: true, errorMessage: null);

      // Disable notifications and send stop command
      await _bleManager.disableDataStreamNotifications();
      await _bleManager.sendStopCommand();

      // Complete current session and preserve it for save/discard decision
      final currentSession = state.currentSession;
      TrainingSessionEntity? completedSession;
      if (currentSession != null) {
        // Get temporal data blob BEFORE resetting HF service (for max pull and sustainable force)
        Uint8List? temporalDataBlob;
        if (state.trainingType == 'max_pull' || state.trainingType == 'sustainable_force') {
          debugPrint('🗜️ [TrainingLifecycleManagerService] Getting temporal data for trainingType: ${state.trainingType}');
          final stats = _hfDataService.getStatistics();
          debugPrint('📈 [TrainingLifecycleManagerService] HF Data stats before compression - dataPoints: ${stats['totalSamplesCollected']}, events: ${stats['totalEventsGenerated']}');

          temporalDataBlob = await _hfDataService.getFinalCompressedData();

          if (temporalDataBlob != null && temporalDataBlob.isNotEmpty) {
            debugPrint('✅ [TrainingLifecycleManagerService] Temporal data blob created successfully - ${temporalDataBlob.length} bytes');
          } else {
            debugPrint('❌ [TrainingLifecycleManagerService] Temporal data blob is null or empty!');
          }
        } else {
          debugPrint('ℹ️ [TrainingLifecycleManagerService] No temporal data collection for trainingType: ${state.trainingType}');
        }
        
        completedSession = _sessionController.completeSession(currentSession);
        
        // Add temporal data to completed session (for max pull and sustainable force)
        if (temporalDataBlob != null) {
          debugPrint('📎 [TrainingLifecycleManagerService] Attaching temporal data blob to completed session (${temporalDataBlob.length} bytes)');
          completedSession = completedSession.copyWith(temporalDataBlob: temporalDataBlob);
        } else {
          debugPrint('⚠️ [TrainingLifecycleManagerService] No temporal data blob to attach to session');
        }
      }

      // Stop timers and cleanup
      _uiManager.stopUiUpdateTimer();
      
      // Reset high-frequency data collection service to clear temporal data for next session
      _hfDataService.reset();
      debugPrint('🧹 [TrainingLifecycleManagerService] HFDataService reset - temporal data cleared for next session');
      
      // Verify reset was successful
      final stats = _hfDataService.getStatistics();
      debugPrint('🔍 [TrainingLifecycleManagerService] Post-reset verification: ${stats['totalSamplesCollected']} samples, ${stats['totalEventsGenerated']} events');

      updatedState = updatedState.copyWith(
        isStopping: false,
        isTrainingActive: false,
        recentDataBuffer: [],
        currentSession: null, // Clear active session
        unsavedSession: completedSession, // Preserve completed session for save/discard
        enduranceTrainingCompleted: false, // Reset completion flag when stopping
      );
      
      // Session preserved for save/discard decision

      // Notify lifecycle manager that training stopped
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      await lifecycleManager.onTrainingStopped();
      
      return TrainingLifecycleResult(
        updatedState: updatedState,
        shouldReturn: false,
      );
    } catch (e) {
      final errorState = state.copyWith(
        isStopping: false,
        errorMessage: 'Failed to stop training: $e',
        enduranceTrainingCompleted: false, // Reset completion flag even on error
      );
      
      return TrainingLifecycleResult(
        updatedState: errorState,
        shouldReturn: false,
      );
    }
  }
}

class TrainingLifecycleResult {
  final TrainingModeState updatedState;
  final bool shouldReturn;

  TrainingLifecycleResult({
    required this.updatedState,
    required this.shouldReturn,
  });
}