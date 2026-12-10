import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart';
import 'package:forma_training/features/device/domain/services/training_data_handler.dart';
import 'package:forma_training/features/device/domain/services/training_lifecycle_service.dart';
import 'package:forma_training/features/device/domain/services/training_state_manager.dart';
import 'package:forma_training/features/device/domain/services/training_tare_service.dart';
import 'package:forma_training/features/train/data/services/high_frequency_data_collection_service.dart';

void main() {
  const tare = TrainingTareService();

  TrainingSessionEntity session({double value = 0, double offset = 0}) =>
      TrainingSessionEntity(
        sessionId: 's',
        deviceId: 'd',
        startTime: DateTime(2026, 12, 10),
        status: TrainingSessionStatus.active,
        currentValue: value,
        tareOffset: offset,
      );

  test('zeroes the shown value, adding to an earlier offset', () {
    final state = TrainingModeState(
      isTrainingActive: true,
      trainingType: 'structured_training',
      currentSession: session(value: 2, offset: 1),
    );
    final result = tare.tare(state, linkHasProblem: false).currentSession!;
    expect(result.tareOffset, 3);
    expect(result.currentValue, 0);
  });

  test('before the lazy session exists the offset is kept for it', () {
    const state = TrainingModeState(
      isTrainingActive: true,
      trainingType: 'max_pull',
      recentDataBuffer: [1.0, 1.5],
      pendingTareOffset: 0.5,
    );
    expect(tare.tare(state, linkHasProblem: false).pendingTareOffset, 2.0);
  });

  test('nothing to zero is an error, not a silent no-op', () {
    const noReading =
        TrainingModeState(isTrainingActive: true, trainingType: 'playground');
    expect(() => tare.tare(noReading, linkHasProblem: false), throwsStateError);
    const notRunning = TrainingModeState(trainingType: 'max_pull');
    expect(() => tare.tare(notRunning, linkHasProblem: false), throwsStateError);
  });

  test('a paused session or a link with a problem cannot be zeroed', () {
    final live = TrainingModeState(
      isTrainingActive: true,
      trainingType: 'max_pull',
      currentSession: session(value: 3),
    );
    expect(() => tare.tare(live, linkHasProblem: true), throwsStateError);
    expect(
        () => tare.tare(live.copyWith(isBackgroundPaused: true),
            linkHasProblem: false),
        throwsStateError);
    // Nothing moved: the stale reading was not added to the offset
    expect(live.currentSession!.tareOffset, 0);
  });

  tareBeforeFirstPullTests();
}

class _NoLifecycle implements TrainingLifecycleService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// A 3-byte device packet carrying [kg] (one decimal).
List<int> _packet(double kg) {
  final encoded = (kg * 10).round();
  return [encoded & 0xFF, (encoded >> 8) & 0x0F, 0];
}

void tareBeforeFirstPullTests() {
  test('tare before the first pull zeroes the reading shown', () {
    final manager = TrainingStateManager(
      dataHandler: TrainingDataHandler(),
      lifecycleService: _NoLifecycle(),
      hfDataService: HighFrequencyDataCollectionService(),
    );
    var state = const TrainingModeState(
      isTrainingActive: true,
      trainingType: 'playground',
      lazySessionDeviceId: 'd',
      lazySessionCorrelationId: 'c',
    );
    TrainingModeState feed(double kg) => manager.processTrainingData(
          data: _packet(kg),
          state: state,
          onPerformAutomaticHandSwitch: () {},
        );

    state = feed(2.0);
    expect(state.currentSession, isNull);
    expect(state.recentDataBuffer.last, closeTo(2.0, 1e-9));

    const tare = TrainingTareService();
    state = tare.tare(state, linkHasProblem: false);
    expect(state.pendingTareOffset, closeTo(2.0, 1e-9));
    // A second tap before the next packet adds nothing
    expect(tare.tare(state, linkHasProblem: false).pendingTareOffset, closeTo(2.0, 1e-9));

    state = feed(2.0);
    expect(state.recentDataBuffer.last, closeTo(0.0, 1e-9));
  });
}
