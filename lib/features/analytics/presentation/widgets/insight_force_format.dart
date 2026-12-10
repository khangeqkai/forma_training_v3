import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/unit_conversion_service.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';

/// Shows forces stored in kg in the user's unit (kg or lbs).
class InsightForceFormat {
  const InsightForceFormat(this.isMetric);

  /// The user's unit preference, watched (rebuilds when it changes).
  factory InsightForceFormat.watch(WidgetRef ref) =>
      InsightForceFormat(ref.watch(profileControllerProvider).isMetricUnits);

  final bool isMetric;

  String get unit => isMetric ? 'kg' : 'lbs';

  double convert(double kg) =>
      isMetric ? kg : UnitConversionService.kgToLbs(kg);

  /// "34.1"
  String value(double kg) => convert(kg).toStringAsFixed(1);

  /// "34.1 kg" / "75.2 lbs"; [decimals] digits, [gap] between value and unit.
  String withUnit(double kg, {int decimals = 1, String gap = ' '}) =>
      '${convert(kg).toStringAsFixed(decimals)}$gap$unit';

  /// "kg/s" or "lbs/s"
  String get rateUnit => '$unit/s';

  /// A rate stored in kg/s, in the user's unit: "120 kg/s".
  String rateWithUnit(double kgPerSecond, {int decimals = 0}) =>
      '${convert(kgPerSecond).toStringAsFixed(decimals)} $rateUnit';

  /// Chart axis label for a value in kg: "40kg" / "88lbs".
  String axisLabel(double kg) => '${convert(kg).round()}$unit';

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
