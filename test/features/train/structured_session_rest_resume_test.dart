import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/presentation/controllers/training_session_controller.dart';

void main() {
  test('resuming a rest keeps the time rested before the pause', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller =
        container.read(trainingSessionControllerProvider('p').notifier);
    // Seed a state in the middle of a 30 s rest with 20 s left.
    controller.state = controller.state.copyWith(
      repetitions: const [
        RepetitionEntity(
            id: 'r', type: RepetitionType.rest, durationSeconds: 30),
      ],
      isActive: true,
      isInRestPhase: true,
      remainingRestTime: 20,
      shouldShowInitialPull: false,
    );

    controller.resumeRestAfterPause();

    final state = container.read(trainingSessionControllerProvider('p'));
    final rested = DateTime.now().difference(state.repStartTime!);
    expect(rested.inSeconds, inInclusiveRange(10, 11));
    expect(state.shouldShowInitialPull, isFalse);
    expect(state.isInRestPhase, isTrue);
  });

  test('resuming without a rest in progress throws', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller =
        container.read(trainingSessionControllerProvider('p').notifier);
    expect(controller.resumeRestAfterPause, throwsStateError);
  });
}
