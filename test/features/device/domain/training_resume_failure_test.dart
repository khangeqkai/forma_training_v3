import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/domain/entities/ble_device_entity.dart';
import 'package:forma_training/features/device/domain/entities/device_connection_state.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart';
import 'package:forma_training/features/device/domain/services/training_ble_manager.dart';
import 'package:forma_training/features/device/domain/services/training_pause_resume_service.dart';
import 'package:forma_training/features/device/domain/services/training_resume_failures.dart';
import 'package:forma_training/features/train/data/services/high_frequency_data_collection_service.dart';

/// A resume that fails must say why: an expired pause ends the session, a
/// stream that did not restart means the device is disconnected and must be
/// reconnected. Mixing them up disconnected healthy devices.
class _BleManager extends TrainingBleManager {
  _BleManager(super.ref, {required this.startFails});

  final bool startFails;

  @override
  Future<void> initializeBleTestingController(String deviceId) async {}

  @override
  Future<void> enableDataStreamNotifications(
      Function(List<int>) onDataReceived) async {}

  @override
  Future<void> sendStartCommand() async {
    if (startFails) throw Exception('write failed');
  }
}

/// Stands in for the `ref` the service reads the connected devices from.
class _DeviceRef {
  DeviceConnectionState read(Object provider) => const DeviceConnectionState(
        connectedDevices: [
          BleDeviceEntity(
            id: 'device',
            name: 'Forma',
            platformName: 'Forma',
            rssi: 0,
            isConnectable: true,
            isConnected: true,
          ),
        ],
      );
}

final _serviceProvider = Provider.family<TrainingPauseResumeService, bool>(
    (ref, startFails) => TrainingPauseResumeService(
          bleManager: _BleManager(ref, startFails: startFails),
          hfDataService: HighFrequencyDataCollectionService(),
        ));

TrainingPauseResumeService _service({required bool startFails}) {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container.read(_serviceProvider(startFails));
}

TrainingModeState _paused(String trainingType, Duration ago) =>
    TrainingModeState(
      isTrainingActive: true,
      isBackgroundPaused: true,
      trainingType: trainingType,
      backgroundTime: DateTime.now().subtract(ago),
    );

void main() {
  test('structured: paused too long is TrainingPauseExpired', () {
    final state = _paused(
        'structured_training', TrainingPauseResumeService.structuredPauseLimit);

    expect(
      _service(startFails: false)
          .resumeStructuredTraining(state, 'device', (_) {}, _DeviceRef()),
      throwsA(isA<TrainingPauseExpired>()),
    );
  });

  test('max pull: paused too long is TrainingPauseExpired', () {
    final state = _paused(
        'max_pull',
        TrainingPauseResumeService.maxPullPauseLimit +
            const Duration(minutes: 1));

    expect(
      _service(startFails: false)
          .resumeMaxPullTraining(state, 'device', (_) {}, _DeviceRef()),
      throwsA(isA<TrainingPauseExpired>()),
    );
  });

  test('structured: a start command that fails is TrainingStreamRestartFailed',
      () {
    final state = _paused('structured_training', const Duration(minutes: 1));

    expect(
      _service(startFails: true)
          .resumeStructuredTraining(state, 'device', (_) {}, _DeviceRef()),
      throwsA(isA<TrainingStreamRestartFailed>()),
    );
  });

  test('structured: a restarted stream resumes the session', () async {
    final state = _paused('structured_training', const Duration(minutes: 1));

    final patch = await _service(startFails: false)
        .resumeStructuredTraining(state, 'device', (_) {}, _DeviceRef());

    expect(patch(state).isBackgroundPaused, isFalse);
  });
}
