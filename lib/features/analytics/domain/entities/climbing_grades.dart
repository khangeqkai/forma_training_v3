/// The grades an expected finger strength is looked up from: a scale and
/// a grade on it, for bouldering and for sport climbing.
class ClimbingGrades {
  const ClimbingGrades({
    this.boulderingScale,
    this.boulderingGrade,
    this.sportScale,
    this.sportGrade,
  });

  final String? boulderingScale;
  final String? boulderingGrade;
  final String? sportScale;
  final String? sportGrade;

  bool get hasBouldering =>
      (boulderingScale?.isNotEmpty ?? false) &&
      (boulderingGrade?.isNotEmpty ?? false);

  bool get hasSport =>
      (sportScale?.isNotEmpty ?? false) && (sportGrade?.isNotEmpty ?? false);
}
