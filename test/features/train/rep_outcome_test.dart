import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/entities/training_session_state_entity.dart';
import 'package:forma_training/features/train/presentation/utils/rep_outcome.dart';

TrainingSessionStateEntity session({bool down = false, bool failed = false}) =>
    TrainingSessionStateEntity(
      profileId: 'p',
      repetitions: const [],
      isShowingDown: down,
      isFailedDown: failed,
    );

void main() {
  test('ending in the green release state records success', () {
    final outcome = decideRepOutcome(
        session: session(down: true),
        maxForceKg: 20,
        end: RepEnd.workoutEnded);
    expect(outcome, RepOutcome.success);
    expect(outcome.storedCode, 'success');
  });

  test('ending in the failed release state records failed_low_force', () {
    final outcome = decideRepOutcome(
        session: session(down: true, failed: true),
        maxForceKg: 20,
        end: RepEnd.workoutEnded);
    expect(outcome.storedCode, 'failed_low_force');
  });

  test('ending mid-pull records abandoned, never-pulled records nothing', () {
    expect(
        decideRepOutcome(
            session: session(), maxForceKg: 5, end: RepEnd.workoutEnded),
        RepOutcome.abandoned);
    expect(
        decideRepOutcome(
            session: session(), maxForceKg: 1, end: RepEnd.workoutEnded),
        RepOutcome.notRecorded);
  });

  test('skip: success after the hold, failed after a pull, else skipped', () {
    expect(
        decideRepOutcome(
            session: session(down: true), maxForceKg: 9, end: RepEnd.skipped),
        RepOutcome.success);
    expect(
        decideRepOutcome(
            session: session(), maxForceKg: 9, end: RepEnd.skipped),
        RepOutcome.failed);
    expect(
        decideRepOutcome(
            session: session(), maxForceKg: 0.5, end: RepEnd.skipped),
        RepOutcome.skipped);
  });

  test('grace expiry fails the rep', () {
    expect(
        decideRepOutcome(
            session: session(), maxForceKg: 9, end: RepEnd.graceExpired),
        RepOutcome.failed);
  });
}
