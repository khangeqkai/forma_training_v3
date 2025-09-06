import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/training_session_entity.dart';
import 'training_ble_manager.dart';
import 'training_session_controller.dart';
import 'training_ui_manager.dart';
import 'endurance_session_service.dart';
import 'training_lifecycle_manager.dart';
import '../../../train/presentation/controllers/endurance_profile_controller.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';
import '../../presentation/controllers/training_mode_controller.dart';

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
      _hfDataService.initialize(trainingMode: trainingType);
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


  /// Initialize lifecycle callbacks when training starts
  void _initializeLifecycleCallbacks(Ref ref) {
    TrainingLifecycleManager.initializeLifecycleCallbacks(
      ref: ref,
      onStopTraining: () async {
        // Handle training pause based on training type when app goes to background
        final trainingController = ref.read(trainingModeControllerProvider.notifier);
        final trainingState = ref.read(trainingModeControllerProvider);
        
        if (trainingState.trainingType == 'max_pull') {
          // Max pull: Pause training for potential resume
          await trainingController.pauseMaxPullTraining();
        } else if (trainingState.trainingType == 'endurance') {
          // Endurance: Pause training for potential resume (same as max pull)
          await trainingController.pauseEnduranceTraining();
        } else {
          // Other training types: Use stop (legacy behavior)
          await trainingController.stopTrainingMode();
        }
      },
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