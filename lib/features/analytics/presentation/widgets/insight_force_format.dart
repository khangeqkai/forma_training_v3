import '../../../../core/services/unit_conversion_service.dart';

/// Shows forces stored in kg in the user's unit (kg or lbs).
class InsightForceFormat {
  const InsightForceFormat(this.isMetric);

  final bool isMetric;

  String get unit => isMetric ? 'kg' : 'lbs';

  double convert(double kg) =>
      isMetric ? kg : UnitConversionService.kgToLbs(kg);

  /// "34.1"
  String value(double kg) => convert(kg).toStringAsFixed(1);

  /// "+1.4 kg", "−0.6 kg", "±0.0 kg"
  String signedDelta(double kg) {
    final shown = convert(kg);
    final rounded = double.parse(shown.toStringAsFixed(1));
    final sign = rounded > 0 ? '+' : (rounded < 0 ? '−' : '±');
    return '$sign${rounded.abs().toStringAsFixed(1)} $unit';
  }

  /// "2 min", "90 s", "1 min 30 s"
  static String duration(int seconds) {
    if (seconds < 60) return '$seconds s';
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    return rest == 0 ? '$minutes min' : '$minutes min $rest s';
  }
}
