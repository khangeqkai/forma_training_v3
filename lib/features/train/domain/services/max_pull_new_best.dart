/// Whether a hand's max from this session beats its record on the chosen
/// edge. Both are compared as saved, to one decimal. A hand that did not
/// pull, or has no record on the edge yet (first test, or never pulled with
/// that hand), is not a new best: there is nothing to beat.
bool isMaxPullNewBest({
  required double sessionKg,
  required double? recordKg,
}) {
  final session = _asSaved(sessionKg);
  if (session <= 0 || recordKg == null) return false;
  final record = _asSaved(recordKg);
  return record > 0 && session > record;
}

double _asSaved(double kg) => double.parse(kg.toStringAsFixed(1));
