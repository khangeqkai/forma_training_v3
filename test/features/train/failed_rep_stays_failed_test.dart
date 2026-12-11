import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/domain/entities/training_session_entity.dart';
import 'package:forma_training/features/train/data/services/high_frequency_data_collection_service.dart';
import 'package:forma_training/features/train/presentation/controllers/training_session_controller.dart';
import 'package:forma_training/features/train/presentation/utils/rep_outcome.dart';

(double, HandSelection) s(double kg) => (kg, HandSelection.left);

void main() {
  group('a failed rep stays failed', () {
    test('showDownState() after a failed down state does not clear it', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = trainingSessionControllerProvider('p');
      final controller = container.read(provider.notifier);

      controller.showDownState(isFailed: true);
      controller.showDownState();

      final session = container.read(provider);
      expect(session.isFailedDown, isTrue);
      expect(
          decideRepOutcome(
              session: session, maxForceKg: 20, end: RepEnd.released),
          RepOutcome.failed);
    });

    test('a first showDownState() is a success', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = trainingSessionControllerProvider('p');
      container.read(provider.notifier).showDownState();
      expect(
          decideRepOutcome(
              session: container.read(provider),
              maxForceKg: 20,
              end: RepEnd.released),
          RepOutcome.success);
    });

    test('hideDownState lets the next rep start clean', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = trainingSessionControllerProvider('p');
      final controller = container.read(provider.notifier);
      controller.showDownState(isFailed: true);
      controller.hideDownState();
      controller.showDownState();
      expect(container.read(provider).isFailedDown, isFalse);
    });
  });

  group('rep averages and samples use pulling samples only', () {
    final samples = [s(0.5), s(2), s(10), s(12), s(1), s(0), s(0)];

    test('average ignores samples below the pull threshold', () {
      expect(HighFrequencyDataCollectionService.averagePullForce(samples),
          closeTo(8, 1e-9));
    });

    test('average of a rep with no pulling samples is 0', () {
      expect(
          HighFrequencyDataCollectionService.averagePullForce([s(0), s(1)]),
          0);
    });

    test('idle samples before and after the pull are trimmed', () {
      final trimmed = HighFrequencyDataCollectionService.trimIdleEdges(samples);
      expect(trimmed.map((e) => e.$1), [2, 10, 12]);
    });

    test('a rep with no pulling samples trims to nothing', () {
      expect(HighFrequencyDataCollectionService.trimIdleEdges([s(1), s(0)]),
          isEmpty);
    });

    test('duration and average come from the collected rep', () {
      // Readings 100 ms apart: 3 pulling samples are 0.3 s
      var now = Duration.zero;
      final service = HighFrequencyDataCollectionService(elapsed: () => now)
        ..initialize(trainingMode: 'structured_training')
        ..startCollectingForRep();
      for (final kg in [2.0, 20.0, 20.0, 0.0, 0.0, 0.0]) {
        service.addDataPoint(kg, HandSelection.left);
        now += const Duration(milliseconds: 100);
      }
      expect(service.getRepPullSeconds(), 0.3);
      expect(service.getRepAvgForce(), closeTo(14, 1e-9));
      expect(service.getTimeAboveTarget(15), 0.2);
    });

    test('rep times follow the real reading rate, not an assumed 60 Hz', () {
      // 10 s of pulling from a sensor sending 67 readings a second
      var now = Duration.zero;
      final service = HighFrequencyDataCollectionService(elapsed: () => now)
        ..initialize(trainingMode: 'structured_training')
        ..startCollectingForRep();
      for (var i = 0; i < 670; i++) {
        service.addDataPoint(20, HandSelection.left);
        now += const Duration(microseconds: 1000000 ~/ 67);
      }
      expect(service.getRepPullSeconds(), 10.0);
      expect(service.getTimeAboveTarget(15), 10.0);
    });

    test('a stall in the readings does not lengthen the rep', () {
      // 5 s at 60 Hz with a 3 s gap (a reconnect) in the middle
      var now = Duration.zero;
      final service = HighFrequencyDataCollectionService(elapsed: () => now)
        ..initialize(trainingMode: 'structured_training')
        ..startCollectingForRep();
      for (var i = 0; i < 300; i++) {
        if (i == 150) now += const Duration(seconds: 3);
        service.addDataPoint(20, HandSelection.left);
        now += const Duration(microseconds: 1000000 ~/ 60);
      }
      expect(service.getRepPullSeconds(), 5.0);
    });
  });
}
