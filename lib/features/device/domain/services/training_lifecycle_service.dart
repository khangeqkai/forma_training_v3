import 'package:flutter/foundation.dart';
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
    // Initialize lifecycle callbacks on first training start
    _initializeLifecycleCallbacks(ref);

    // Ensure device is ready for training
    await _ensureDeviceReady(deviceId);

    // Send start command but DON'T create session yet for max_pull and playground
    await _bleManager.sendStartCommand();
    final correlationId = DateTime.now().millisecondsSinceEpoch.toString();
    
    TrainingSessionEntity? session;
    var selectedHand = HandSelection.none;
    
    // Only create session immediately for endurance (needs profile data)
    if (trainingType == 'endurance') {
      final enduranceProfileState = ref.read(enduranceProfileControllerProvider);
      final selectedProfile = enduranceProfileState.selectedProfile;
      
      if (selectedProfile != null) {
        // Create session immediately for endurance since it needs profile configuration
        session = _sessionController.createSession(deviceId, correlationId);
        
        // Use service to initialize endurance session
        session = _enduranceSessionService.initializeEnduranceSession(
          session: session,
          profile: selectedProfile,
        );
        
        // Set initial hand selection using service
        selectedHand = _enduranceSessionService.getInitialHandSelection(selectedProfile.targetHands);
      }
    } else if (trainingType == 'max_pull' || trainingType == 'playground') {
      // For max_pull and playground, don't create session yet - wait for user activity
      selectedHand = HandSelection.right;  // Set default hand
      session = null; // Session will be created when user first pulls above threshold
    } else {
      // For other training types, create session immediately (legacy behavior)
      session = _sessionController.createSession(deviceId, correlationId);
    }

    // Enable notifications
    await _bleManager.enableDataStreamNotifications(onDataReceived);

    // Initialize high-frequency data collection for max pull, sustainable force, and endurance sessions
    if (trainingType == 'max_pull' || trainingType == 'sustainable_force' || trainingType == 'endurance') {
      debugPrint('🔥 [TrainingLifecycleService] Initializing HF Data Service for trainingType: $trainingType');
      _hfDataService.reset();
      _hfDataService.initialize(trainingMode: trainingType);
      debugPrint('✅ [TrainingLifecycleService] HF Data Service initialized successfully for $trainingType');
    } else {
      debugPrint('⚠️ [TrainingLifecycleService] HF Data Service NOT initialized for trainingType: $trainingType');
    }

    // Enable auto-switching for max pull and sustainable force training
    final isAutoSwitchingEnabled = trainingType == 'max_pull' || trainingType == 'sustainable_force';

    // Notify lifecycle manager that training started
    final lifecycleManager = ref.read(appLifecycleManagerProvider);
    await lifecycleManager.onTrainingStarted(deviceId, trainingType: trainingType);

    return (
      session: session, // May be null for lazy creation
      deviceId: deviceId,
      correlationId: correlationId,
      selectedHand: selectedHand,
      isAutoSwitchingEnabled: isAutoSwitchingEnabled,
    );
  }

  /// Create session lazily when user first starts training (for max_pull and playground)
  TrainingSessionEntity createLazySession(String deviceId, String correlationId) {
    return _sessionController.createSession(deviceId, correlationId);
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