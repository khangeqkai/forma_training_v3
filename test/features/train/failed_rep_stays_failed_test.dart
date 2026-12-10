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

    test('sample count and average come from the collected rep', () {
      final service = HighFrequencyDataCollectionService()
        ..initialize(trainingMode: 'structured_training')
        ..startCollectingForRep();
      for (final kg in [2.0, 20.0, 20.0, 0.0, 0.0, 0.0]) {
        service.addDataPoint(kg, HandSelection.left);
      }
      expect(service.getRepSampleCount(), 3);
      expect(service.getRepAvgForce(), closeTo(14, 1e-9));
      expect(service.getTimeAboveTarget(15), 0.0);
    });
  });
}
