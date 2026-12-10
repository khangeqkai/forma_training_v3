import '../entities/training_breakdown_analytics_entity.dart';
import '../entities/training_session_analytics_entity.dart';

/// The hand a work rep was done with.
enum TrainingHand { left, right }

/// Finds the planned rep behind a recorded one.
///
/// `set_index` and `rep_index` are 1-based, and `rep_index` counts rest
/// periods too, so a recorded rep maps straight onto
/// `sets[setIndex - 1].repetitions[repIndex - 1]` of the session's snapshot.
/// A recorded rep that does not line up with the plan is an error, never
/// guessed at.
class RepHandResolver {
  const RepHandResolver();

  RepSnapshot plannedRep(
    TrainingProfileSnapshot profile,
    TrainingBreakdownAnalyticsEntity rep,
  ) {
    final setIndex = rep.setIndex - 1;
    if (setIndex < 0 || setIndex >= profile.sets.length) {
      throw FormatException(
          'Set ${rep.setIndex} is not in this session\'s training plan');
    }
    final set = profile.sets[setIndex];
    final repIndex = rep.repIndex - 1;
    if (repIndex < 0 || repIndex >= set.repetitions.length) {
      throw FormatException('Set ${rep.setIndex} rep ${rep.repIndex} '
          'is not in this session\'s training plan');
    }
    final planned = set.repetitions[repIndex];
    final plannedRest = planned.type == 'rest';
    if (plannedRest != rep.isRestRep) {
      throw FormatException('Set ${rep.setIndex} rep ${rep.repIndex} was '
          'recorded as ${rep.repType} but planned as ${planned.type}');
    }
    return planned;
  }

  /// The hand of a recorded work rep.
  TrainingHand handOf(
    TrainingProfileSnapshot profile,
    TrainingBreakdownAnalyticsEntity rep,
  ) {
    final planned = plannedRep(profile, rep);
    return handOfPlanned(planned);
  }

  /// The 1-based number of a work rep among the work reps of its set (rests
  /// are not counted), the number every rep card shows.
  int workOrdinal(TrainingProfileSnapshot profile, int setIndex, int repIndex) {
    if (setIndex < 1 || setIndex > profile.sets.length) {
      throw FormatException(
          'Set $setIndex is not in this session\'s training plan');
    }
    final repetitions = profile.sets[setIndex - 1].repetitions;
    if (repIndex < 1 || repIndex > repetitions.length) {
      throw FormatException('Set $setIndex rep $repIndex '
          'is not in this session\'s training plan');
    }
    var ordinal = 0;
    for (var i = 0; i < repIndex; i++) {
      if (repetitions[i].type != 'rest') ordinal++;
    }
    return ordinal;
  }

  /// The hand of a planned work rep.
  TrainingHand handOfPlanned(RepSnapshot planned) {
    switch (planned.type) {
      case 'left':
        return TrainingHand.left;
      case 'right':
        return TrainingHand.right;
      default:
        throw FormatException(
            'Planned rep ${planned.id} is "${planned.type}", not a work rep');
    }
  }
}

/// The number a recorded work rep is shown under, so no widget formats the
/// raw `rep_index` (which counts rests).
extension WorkRepNumber on TrainingSessionAnalyticsEntity {
  int workRepNumber(TrainingBreakdownAnalyticsEntity rep) =>
      const RepHandResolver()
          .workOrdinal(trainingProfileSnapshot, rep.setIndex, rep.repIndex);
}
