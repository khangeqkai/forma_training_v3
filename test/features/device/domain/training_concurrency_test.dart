import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart';
import 'package:forma_training/features/device/domain/services/serial_task_queue.dart';
import 'package:forma_training/features/device/domain/services/training_ble_manager.dart';
import 'package:forma_training/features/device/domain/services/training_data_handler.dart';
import 'package:forma_training/features/device/domain/services/training_lifecycle_service.dart';
import 'package:forma_training/features/device/domain/services/training_pull_check.dart';
import 'package:forma_training/features/device/domain/services/training_state_manager.dart';
import 'package:forma_training/features/train/data/services/high_frequency_data_collection_service.dart';

final _bleProvider = Provider<TrainingBleManager>(TrainingBleManager.new);

TrainingStateManager _manager(ProviderContainer container) {
  final hf = HighFrequencyDataCollectionService();
  return TrainingStateManager(
    dataHandler: TrainingDataHandler(),
    lifecycleService: TrainingLifecycleService(
      bleManager: container.read(_bleProvider),
      hfDataService: hf,
    ),
    hfDataService: hf,
  );
}

TrainingSessionEntity _session({
  required int totalGestureEvents,
  required List<DateTime> gestureEventTimes,
}) =>
    TrainingSessionEntity(
      sessionId: '1',
      deviceId: 'device',
      startTime: DateTime(2026, 12, 10),
      status: TrainingSessionStatus.active,
      totalGestureEvents: totalGestureEvents,
      gestureEventTimes: gestureEventTimes,
    );

void main() {
  group('SerialTaskQueue', () {
    test('runs operations one after the other', () async {
      final queue = SerialTaskQueue();
      final log = <String>[];
      final gate = Completer<void>();

      final first = queue.run(() async {
        log.add('first start');
        await gate.future;
        log.add('first end');
      });
      final second = queue.run(() async => log.add('second'));

      await Future<void>.delayed(Duration.zero);
      expect(log, ['first start']);
      gate.complete();
      await Future.wait([first, second]);
      expect(log, ['first start', 'first end', 'second']);
    });

    test('a failure reaches its caller and does not stop the queue', () async {
      final queue = SerialTaskQueue();
      final failing = queue.run<void>(() async => throw StateError('x'));
      final next = queue.run(() async => 7);

      await expectLater(failing, throwsStateError);
      expect(await next, 7);
    });
  });

  group('automatic hand switch', () {
    test('still fires once an old gesture event has been pruned', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final manager = _manager(container);

      // One event, older than the ten minutes the handler keeps: adding
      // the next one drops it, so the list does not grow
      final old = DateTime.now().subtract(const Duration(minutes: 11));
      final state = TrainingModeState(
        isTrainingActive: true,
        trainingType: 'max_pull',
        isAutoSwitchingEnabled: true,
        currentSession: _session(
          totalGestureEvents: 1,
          gestureEventTimes: [old],
        ),
      );

      var switches = 0;
      final next = manager.processTrainingData(
        // Gesture bit set, 0 kg
        data: const [0x00, 0x10, 0x00],
        state: state,
        onPerformAutomaticHandSwitch: () => switches++,
      );

      expect(next.currentSession!.totalGestureEvents, 2);
      expect(next.currentSession!.gestureEventTimes, hasLength(1));
      expect(switches, 1);
      expect(next.recentGestureEvents, hasLength(1));
    });
  });

  group('isPulling', () {
    TrainingModeState reading(double kg, {bool paused = false}) =>
        TrainingModeState(
          isTrainingActive: true,
          isBackgroundPaused: paused,
          currentSession: _session(totalGestureEvents: 0, gestureEventTimes: [])
              .copyWith(currentValue: kg),
        );

    test('a live reading above the threshold is pulling', () {
      expect(isPulling(reading(12), linkHasProblem: false), isTrue);
      expect(isPulling(reading(5), linkHasProblem: false), isFalse);
    });

    test('a stale reading is not pulling', () {
      expect(isPulling(reading(12, paused: true), linkHasProblem: false),
          isFalse);
      expect(isPulling(reading(12), linkHasProblem: true), isFalse);
    });
  });
}
