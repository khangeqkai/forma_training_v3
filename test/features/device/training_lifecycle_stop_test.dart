import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/providers/app_lifecycle_provider.dart';
import 'package:forma_training/core/services/app_lifecycle_manager.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart';
import 'package:forma_training/features/device/domain/services/training_ble_manager.dart';
import 'package:forma_training/features/device/domain/services/training_lifecycle_service.dart';
import 'package:forma_training/features/train/data/services/high_frequency_data_collection_service.dart';

/// Stopping a session decides whether the next max pull opens on the save
/// page: only a stopped max pull may leave a session awaiting save, and no
/// stop may leave the next session paused.
class _SilentBleManager extends TrainingBleManager {
  _SilentBleManager(super.ref);

  @override
  Future<void> disableDataStreamNotifications() async {}

  @override
  Future<void> sendStopCommand() async {}
}

class _NoWakeLockManager extends AppLifecycleManager {
  _NoWakeLockManager(super.ref);

  @override
  Future<void> onTrainingStopped() async {}
}

final _stopProvider =
    FutureProvider.family<TrainingModeState, TrainingModeState>(
        (ref, state) async {
  final service = TrainingLifecycleService(
    bleManager: _SilentBleManager(ref),
    hfDataService: HighFrequencyDataCollectionService(),
  );
  final result =
      await service.stopTrainingMode(state: state, ref: ref, force: true);
  return result.updatedState;
});

Future<TrainingModeState> _stop(TrainingModeState state) async {
  final container = ProviderContainer(overrides: [
    appLifecycleManagerProvider.overrideWith(_NoWakeLockManager.new),
  ]);
  addTearDown(container.dispose);
  return container.read(_stopProvider(state).future);
}

TrainingModeState _active(String trainingType) => TrainingModeState(
      isTrainingActive: true,
      trainingType: trainingType,
      currentSession: TrainingSessionEntity(
        sessionId: '1',
        deviceId: 'device',
        startTime: DateTime(2026, 12, 10),
        status: TrainingSessionStatus.active,
      ),
    );

void main() {
  test('a stopped max pull keeps its session for the save page', () async {
    final stopped = await _stop(_active('max_pull'));

    expect(stopped.unsavedSession?.sessionId, '1');
    expect(stopped.unsavedSession?.status, TrainingSessionStatus.completed);
  });

  for (final trainingType in ['structured_training', 'playground', 'taring']) {
    test('a stopped $trainingType leaves no session awaiting save', () async {
      final stopped = await _stop(_active(trainingType));

      expect(stopped.unsavedSession, isNull);
      expect(stopped.currentSession, isNull);
    });
  }

  test('a session stopped while paused does not leave the next one paused',
      () async {
    final stopped = await _stop(_active('structured_training').copyWith(
      isBackgroundPaused: true,
      backgroundTime: DateTime(2026, 12, 10),
      pausedDataIndex: 42,
    ));

    expect(stopped.isBackgroundPaused, isFalse);
    expect(stopped.backgroundTime, isNull);
    expect(stopped.pausedDataIndex, isNull);
  });
}
