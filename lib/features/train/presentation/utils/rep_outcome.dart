import '../../domain/entities/training_session_state_entity.dart';
import 'structured_session_skip.dart';

/// Why the work rep in progress is being finished.
enum RepEnd {
  /// The user let go below the pull threshold (hold done, or failed).
  released,

  /// The grace period under the target ran out.
  graceExpired,

  /// The user skipped the rep.
  skipped,

  /// The user ended the workout during the rep.
  workoutEnded,
}

/// What a finished work rep is recorded as.
enum RepOutcome {
  /// The hold completed. Stored as `success`.
  success('success'),

  /// Failed, or the user pulled and did not finish. Stored as
  /// `failed_low_force`.
  failed('failed_low_force'),

  /// The workout ended mid-pull. Stored as `abandoned`.
  abandoned('abandoned'),

  /// Skipped without ever pulling: a skipped row, no force data.
  skipped(null),

  /// The rep never started and the workout ended: no row.
  notRecorded(null);

  const RepOutcome(this.storedCode);

  /// The `rep_outcome` text in the breakdown table, null when no force row
  /// is written.
  final String? storedCode;
}

/// Chooses the outcome from the rep's own state, so every way a rep can end
/// (release, grace, skip, end of workout) records the same thing for the
/// same rep.
RepOutcome decideRepOutcome({
  required TrainingSessionStateEntity session,
  required double maxForceKg,
  required RepEnd end,
}) {
  if (session.isShowingDown && !session.isFailedDown) return RepOutcome.success;
  if (session.isShowingDown && session.isFailedDown) return RepOutcome.failed;
  switch (end) {
    case RepEnd.released:
    case RepEnd.graceExpired:
      // Holding began, so the user pulled: it was not held
      return RepOutcome.failed;
    case RepEnd.skipped:
      return StructuredSessionRows.repWasStarted(maxForceKg)
          ? RepOutcome.failed
          : RepOutcome.skipped;
    case RepEnd.workoutEnded:
      return StructuredSessionRows.repWasStarted(maxForceKg)
          ? RepOutcome.abandoned
          : RepOutcome.notRecorded;
  }
}
