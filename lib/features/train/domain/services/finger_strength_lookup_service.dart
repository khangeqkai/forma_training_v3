import 'climbing_finger_strength_data.dart';

class FingerStrengthLookupService {
  /// Returns bouldering finger-strength benchmarks keyed by scale, then grade.
  /// Static reference data (see [kBoulderingFingerStrength]); async signature
  /// retained for call-site compatibility.
  Future<Map<String, Map<String, double>>> loadBoulderingStrengthData() async {
    return kBoulderingFingerStrength;
  }

  /// Returns sport-climbing finger-strength benchmarks keyed by scale, then
  /// grade. Static reference data (see [kSportClimbingFingerStrength]).
  Future<Map<String, Map<String, double>>>
      loadSportClimbingStrengthData() async {
    return kSportClimbingFingerStrength;
  }

  /// Lowest benchmark in a dataset (i.e. the easiest grade). Derived from the
  /// data itself so it can never drift out of sync with the grade tables.
  double _lowestBenchmark(Map<String, Map<String, double>> data) => data.values
      .expand((grades) => grades.values)
      .reduce((a, b) => a < b ? a : b);

  /// Gets finger strength percentage for a specific bouldering grade.
  /// If "I don't know" is selected, treat the user as the easiest grade and
  /// return its benchmark (VB = 30%).
  Future<double?> getBoulderingStrengthPercentage(
      String? scale, String? grade) async {
    if (scale == null || grade == null) return null;

    final data = await loadBoulderingStrengthData();

    // For "I don't know", use the easiest bouldering grade strength (VB = 30%).
    if (scale == "I don't know" || grade == "I don't know") {
      return _lowestBenchmark(data);
    }

    return data[scale]?[grade];
  }

  /// Gets finger strength percentage for a specific sport climbing grade.
  /// If "I don't know" is selected, treat the user as the easiest grade and
  /// return its benchmark (5.6 = 33%).
  Future<double?> getSportClimbingStrengthPercentage(
      String? scale, String? grade) async {
    if (scale == null || grade == null) return null;

    final data = await loadSportClimbingStrengthData();

    // For "I don't know", use the easiest sport climbing grade strength (5.6 = 33%).
    if (scale == "I don't know" || grade == "I don't know") {
      return _lowestBenchmark(data);
    }

    return data[scale]?[grade];
  }
}
