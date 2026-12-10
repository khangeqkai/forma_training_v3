import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/training_session_entity.dart';
import 'training_ble_manager.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';

/// Starts and stops training on the device and owns the session's
/// creation and completion.
class TrainingLifecycleService {
  final TrainingBleManager _bleManager;
  final HighFrequencyDataCollectionService _hfDataService;

  TrainingLifecycleService({
    required TrainingBleManager bleManager,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _bleManager = bleManager,
       _hfDataService = hfDataService;

  /// Start training mode with lazy session creation
  Future<({
    TrainingSessionEntity? session, // Now nullable for lazy creation
    String deviceId,
    String correlationId,
    HandSelection selectedHand,
    bool isAutoSwitchingEnabled,
  })> startTrainingMode({
    required String deviceId,
    required String trainingType,
    required Ref ref,
    required Function(List<int>) onDataReceived,
  }) async {
    // Ensure device is ready for training
    await _ensureDeviceReady(deviceId);

    // Listen first, then tell the device to stream: the first readings are
    // not lost, and a device that won't take notifications never starts.
    await _bleManager.enableDataStreamNotifications(onDataReceived);
    var startSent = false;
    try {
      await _bleManager.sendStartCommand();
      startSent = true;

      // Notify lifecycle manager that training started
      final lifecycleManager = ref.read(appLifecycleManagerProvider);
      await lifecycleManager.onTrainingStarted(deviceId,
          trainingType: trainingType);
    } catch (startError) {
      // Leave the device as it was: not streaming, nothing listening. The
      // start's error is the one reported; a failed undo is added to it.
      final undoErrors = <Object>[];
      if (startSent) {
        try {
          await _bleManager.sendStopCommand();
        } catch (e) {
          undoErrors.add(e);
        }
      }
      try {
        await _bleManager.disableDataStreamNotifications();
      } catch (e) {
        undoErrors.add(e);
      }
      if (undoErrors.isEmpty) rethrow;
      throw StateError(
          'Training did not start ($startError), and stopping the device '
          'again failed (${undoErrors.join('; ')}): turn the device off and on.');
    }

    // Don't create the session yet for max_pull and playground
    final correlationId = DateTime.now().millisecondsSinceEpoch.toString();

    TrainingSessionEntity? session;
    var selectedHand = HandSelection.none;

    if (trainingType == 'max_pull' || trainingType == 'playground') {
      // For max_pull and playground, don't create session yet - wait for user activity
      selectedHand = HandSelection.right;  // Set default hand
      session = null; // Session will be created when user first pulls above threshold
    } else {
      // For other training types, create session immediately
      session = createSession(deviceId);
    }

    // Initialize high-frequency data collection for max pull and structured training sessions
    if (trainingType == 'max_pull' || trainingType == 'structured_training') {
      debugPrint('🔥 [TrainingLifecycleService] Initializing HF Data Service for trainingType: $trainingType');
      _hfDataService.reset();
      _hfDataService.initialize(trainingMode: trainingType);
      debugPrint('✅ [TrainingLifecycleService] HF Data Service initialized successfully for $trainingType');
    } else {
      debugPrint('⚠️ [TrainingLifecycleService] HF Data Service NOT initialized for trainingType: $trainingType');
    }

    // Enable auto-switching for max pull training
    final isAutoSwitchingEnabled = trainingType == 'max_pull';

    return (
      session: session, // May be null for lazy creation
      deviceId: deviceId,
      correlationId: correlationId,
      selectedHand: selectedHand,
      isAutoSwitchingEnabled: isAutoSwitchingEnabled,
    );
  }

  /// Create a new session on [deviceId]. max_pull and playground create it
  /// lazily, when the user first pulls above the threshold.
  TrainingSessionEntity createSession(String deviceId) {
    return TrainingSessionEntity(
      sessionId: DateTime.now().millisecondsSinceEpoch.toString(),
      deviceId: deviceId,
      startTime: DateTime.now(),
      status: TrainingSessionStatus.starting,
    );
  }

  /// Stop training mode and complete session
  Future<TrainingLifecycleResult> stopTrainingMode({
    required TrainingModeState state,
    required Ref ref,
    bool force = false,
  }) async {
    debugPrint('🛑 [TrainingLifecycleService] stopTrainingMode() called - force: $force, isTrainingActive: ${state.isTrainingActive}, isStopping: ${state.isStopping}, isBackgroundPaused: ${state.isBackgroundPaused}');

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

      // Only a max pull is saved from the in-memory session (by
      // MaxPullSessionSavePage). Structured training saves its reps itself,
      // and playground and taring save nothing, so their sessions are dropped
      // here: kept, they would send the next max pull to the save page.
      final currentSession = state.currentSession;
      TrainingSessionEntity? completedSession;
      if (state.trainingType == 'max_pull' && currentSession != null) {
        // Get temporal data blob BEFORE resetting the HF service
        final stats = _hfDataService.getStatistics();
        debugPrint('📈 [TrainingLifecycleService] HF Data stats before compression - dataPoints: ${stats['totalSamplesCollected']}, events: ${stats['totalEventsGenerated']}');

        final temporalDataBlob = await _hfDataService.getFinalCompressedData();

        completedSession = currentSession.copyWith(
          endTime: DateTime.now(),
          status: TrainingSessionStatus.completed,
        );

        if (temporalDataBlob != null && temporalDataBlob.isNotEmpty) {
          debugPrint('📎 [TrainingLifecycleService] Attaching temporal data blob to completed session (${temporalDataBlob.length} bytes)');
          completedSession = completedSession.copyWith(temporalDataBlob: temporalDataBlob);
        } else {
          debugPrint('⚠️ [TrainingLifecycleService] No temporal data blob to attach to session');
        }
      }

      // Reset high-frequency data collection service to clear temporal data for next session
      _hfDataService.reset();
      debugPrint('🧹 [TrainingLifecycleService] HFDataService reset - temporal data cleared for next session');

      updatedState = updatedState.copyWith(
        isStopping: false,
        isTrainingActive: false,
        recentDataBuffer: [],
        currentSession: null, // Clear active session
        unsavedSession: completedSession, // Max pull only: awaits save/discard
        // A session stopped while paused must not leave the next one paused
        isBackgroundPaused: false,
        backgroundTime: null,
        pausedDataIndex: null,
      );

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
      );

      return TrainingLifecycleResult(
        updatedState: errorState,
        shouldReturn: false,
      );
    }
  }

  /// Ensure device is ready for training
  Future<void> _ensureDeviceReady(String deviceId) async {
    if (!_bleManager.hasTrainingCharacteristics()) {
      await _bleManager.initializeBleTestingController(deviceId);

      if (!_bleManager.hasTrainingCharacteristics()) {
        throw Exception(
            'Failed to initialize training characteristics in data source');
      }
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
