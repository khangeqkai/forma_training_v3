import '../../../../core/services/unit_conversion_service.dart';
import '../../../climbing_metrics/domain/entities/climbing_metrics_entity.dart';

/// Height and weight as the profile shows them, in the user's units.
abstract final class BodyMeasurementsFormat {
  /// "178 cm, 68 kg" or "5'10\", 150 lbs".
  static String heightAndWeight(ClimbingMetricsEntity metrics, bool isMetric) {
    if (isMetric) {
      return '${metrics.heightCm.round()} cm, ${metrics.weightKg.round()} kg';
    }
    final height = UnitConversionService.cmToFeetAndInches(metrics.heightCm);
    final lbs = UnitConversionService.kgToLbs(metrics.weightKg).round();
    return '${height.feet}\'${height.inches}", $lbs lbs';
  }
}
