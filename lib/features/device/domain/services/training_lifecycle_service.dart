import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/training_session_entity.dart';
import '../entities/device_sleep_state_entity.dart';
import 'training_ble_manager.dart';
import 'training_session_controller.dart';
import 'training_ui_manager.dart';
import 'endurance_session_service.dart';
import 'training_lifecycle_manager.dart';
import '../../../train/presentation/controllers/endurance_profile_controller.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';

/// Service for managing complete training lifecycle operations
class TrainingLifecycleService {
  final TrainingBleManager _bleManager;
  final TrainingSessionController _sessionController;
  final TrainingUiManager _uiManager;
  final EnduranceSessionService _enduranceSessionService;
  final HighFrequencyDataCollectionService _hfDataService;
  
  TrainingLifecycleService({
    required TrainingBleManager bleManager,
    required TrainingSessionController sessionController,
    required TrainingUiManager uiManager,
    required EnduranceSessionService enduranceSessionService,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _bleManager = bleManager,
       _sessionController = sessionController,
       _uiManager = uiManager,
       _enduranceSessionService = enduranceSessionService,
       _hfDataService = hfDataService;

  /// Start training mode with full initialization
  Future<({
    TrainingSessionEntity session,
    HandSelection selectedHand,
    bool isAutoSwitchingEnabled,
  })> startTrainingMode({
    required String deviceId,
    required String trainingType,
    required Ref ref,
    required Function(List<int>) onDataReceived,
  }) async {
    // Initialize lifecycle callbacks on first training start
    _initializeLifecycleCallbacks(ref);

    // Ensure device is ready for training
    await _ensureDeviceReady(deviceId);

    // Send start command and create session
    await _bleManager.sendStartCommand();
    final correlationId = DateTime.now().millisecondsSinceEpoch.toString();
    var session = _sessionController.createSession(deviceId, correlationId);
    var selectedHand = HandSelection.none;
    
    // Initialize endurance session progress if training type is endurance
    if (trainingType == 'endurance') {
      final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
      final selectedProfile = enduranceProfileState.selectedProfile;
      
      if (selectedProfile != null) {
        // Use service to initialize endurance session
        session = _enduranceSessionService.initializeEnduranceSession(
          session: session,
          profile: selectedProfile,
        );
        
        // Set initial hand selection using service
        selectedHand = _enduranceSessionService.getInitialHandSelection(selectedProfile.targetHands);
      }
    } else if (trainingType == 'max_pull') {
      // Set default hand selection for max pull training
      selectedHand = HandSelection.right;
    }

    // Enable notifications
    await _bleManager.enableDataStreamNotifications(onDataReceived);

    // Initialize high-frequency data collection for max pull and endurance sessions
    if (trainingType == 'max_pull' || trainingType == 'endurance') {
      _hfDataService.reset();
      debugPrint('🚀 [HFDataCollection] Initialized for $trainingType session');
    }

    // Enable auto-switching for max pull training
    final isAutoSwitchingEnabled = trainingType == 'max_pull';

    // Notify lifecycle manager that training started
    final lifecycleManager = ref.read(appLifecycleManagerProvider);
    await lifecycleManager.onTrainingStarted(deviceId, trainingType: trainingType);

    return (
      session: session,
      selectedHand: selectedHand,
      isAutoSwitchingEnabled: isAutoSwitchingEnabled,
    );
  }

  /// Stop training mode with cleanup
  Future<TrainingSessionEntity?> stopTrainingMode({
    TrainingSessionEntity? currentSession,
    bool force = false,
    required Ref ref,
  }) async {
    if (!force) {
      // Even if state says not active, try to send stop command as a safety measure
      try {
        await _bleManager.sendStopCommand();
      } catch (e) {
        // Handle error silently
      }
    }

    // Disable notifications and send stop command
    await _bleManager.disableDataStreamNotifications();
    await _bleManager.sendStopCommand();

    // Complete current session
    TrainingSessionEntity? completedSession;
    if (currentSession != null) {
      completedSession = _sessionController.completeSession(currentSession);
    }

    // Stop timers and cleanup
    _uiManager.stopUiUpdateTimer();

    // Notify lifecycle manager that training stopped
    final lifecycleManager = ref.read(appLifecycleManagerProvider);
    await lifecycleManager.onTrainingStopped();

    return completedSession;
  }

  /// Pause training for navigation
  Future<DeviceSleepState> pauseTrainingForNavigation() async {
    // Send stop command to device to stop data collection
    await _bleManager.sendStopCommand();
    
    // Create sleep state with fixed 150-second timer (2.5 minutes)
    final stopTimestamp = DateTime.now();
    const deviceSleepTimer = Duration(seconds: 150);
    final sleepState = DeviceSleepStateCalculations.createInitialState(
      deviceSleepTimer: deviceSleepTimer,
      stopTimestamp: stopTimestamp,
    );
    
    // Disable notifications to save battery
    await _bleManager.disableDataStreamNotifications();
    
    // Stop UI update timer
    _uiManager.stopUiUpdateTimer();

    return sleepState;
  }

  /// Resume training from navigation
  Future<void> resumeTrainingFromNavigation({
    required String deviceId,
    required Function(List<int>) onDataReceived,
  }) async {
    // Ensure device is ready
    await _ensureDeviceReady(deviceId);
    
    // Send start command to device to resume data collection
    await _bleManager.sendStartCommand();
    
    // Re-enable notifications
    await _bleManager.enableDataStreamNotifications(onDataReceived);
    
    // Restart UI update timer
    _uiManager.startUiUpdateTimer(() {});
  }

  /// Handle device sleep scenario when app was in background too long
  Future<({
    TrainingSessionEntity? completedSession,
    DeviceSleepState sleepState,
  })> handleDeviceSleptWhileInBackground({
    required String deviceId,
    required String trainingType,
    TrainingSessionEntity? currentSession,
  }) async {
    TrainingSessionEntity? completedSession;
    
    if (currentSession != null) {
      completedSession = _sessionController.completeSession(currentSession);
    }
    
    // Create sleep state to show that device is asleep
    final sleepTimestamp = DateTime.now();
    const deviceSleepTimer = Duration(seconds: 150);
    final sleepState = DeviceSleepStateCalculations.createInitialState(
      deviceSleepTimer: deviceSleepTimer,
      stopTimestamp: sleepTimestamp.subtract(deviceSleepTimer),
    );

    await TrainingLifecycleManager.handleDeviceSleptWhileInBackground(
      deviceId: deviceId,
      trainingType: trainingType,
      onNavigateToAdd: () {},
    );

    return (
      completedSession: completedSession,
      sleepState: sleepState,
    );
  }

  /// Initialize lifecycle callbacks when training starts
  void _initializeLifecycleCallbacks(Ref ref) {
    TrainingLifecycleManager.initializeLifecycleCallbacks(
      ref: ref,
      onResumeTraining: (deviceId, {String trainingType = ''}) async => {},
      onPauseTraining: ({bool force = false}) async => {},
      onDeviceSleptWhileInBackground: (deviceId, trainingType) async => {},
    );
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