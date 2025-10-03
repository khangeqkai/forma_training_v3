import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/training_session_entity.dart';
import 'training_ble_manager.dart';
import 'training_session_controller.dart';
import '../../../train/data/services/high_frequency_data_collection_service.dart';
import '../../../../core/providers/app_lifecycle_provider.dart';

/// Service for handling training mode initialization
class TrainingInitializationService {
  final TrainingBleManager _bleManager;
  final TrainingSessionController _sessionController;
  final HighFrequencyDataCollectionService _hfDataService;

  TrainingInitializationService({
    required TrainingBleManager bleManager,
    required TrainingSessionController sessionController,
    required HighFrequencyDataCollectionService hfDataService,
  }) : _bleManager = bleManager,
       _sessionController = sessionController,
       _hfDataService = hfDataService;

  /// Initialize training session with all required setup
  Future<({
    TrainingSessionEntity session,
    HandSelection initialHand,
    bool isAutoSwitchingEnabled,
  })> initializeTrainingSession({
    required String deviceId,
    required String trainingType,
    required WidgetRef ref,
    required Function(List<int>) onDataReceived,
  }) async {
    // Ensure device is ready for training
    await _ensureDeviceReady(deviceId);

    // Send start command and create session
    await _bleManager.sendStartCommand();
    final correlationId = DateTime.now().millisecondsSinceEpoch.toString();
    final session = _sessionController.createSession(deviceId, correlationId);
    const initialHand = HandSelection.none;

    // Enable notifications
    await _bleManager.enableDataStreamNotifications(onDataReceived);

    // Initialize high-frequency data collection for max pull and sustainable force sessions
    if (trainingType == 'max_pull' || trainingType == 'sustainable_force') {
      _hfDataService.reset();
      _hfDataService.initialize(trainingMode: trainingType);
    }

    // Enable auto-switching for max pull and sustainable force training
    final isAutoSwitchingEnabled = trainingType == 'max_pull' || trainingType == 'sustainable_force';

    return (
      session: session,
      initialHand: initialHand,
      isAutoSwitchingEnabled: isAutoSwitchingEnabled,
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

  /// Notify lifecycle manager that training started
  Future<void> notifyTrainingStarted(String deviceId, String trainingType, WidgetRef ref) async {
    final lifecycleManager = ref.read(appLifecycleManagerProvider);
    await lifecycleManager.onTrainingStarted(deviceId, trainingType: trainingType);
  }
}