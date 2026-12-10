import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/core/ble_constants.dart';
import 'package:forma_training/features/device/domain/services/calibration_ui_service.dart';

void main() {
  final service = CalibrationUIService();

  test('accepts weights across the one shared range', () {
    expect(service.validateWeight(BleConstants.calibrationMinWeight).isValid,
        isTrue);
    expect(service.validateWeight(BleConstants.calibrationMaxWeight).isValid,
        isTrue);
    expect(service.validateWeight(20).isValid, isTrue);
  });

  test('rejects missing, too small and too large weights with a reason', () {
    for (final weight in [null, 0.5, 55.0, 100.0]) {
      final result = service.validateWeight(weight);
      expect(result.isValid, isFalse, reason: '$weight');
      expect(result.errorMessage, isNotEmpty, reason: '$weight');
    }
  });

  test('parseWeight reads the field text', () {
    expect(service.parseWeight(' 5 '), 5.0);
    expect(service.parseWeight(''), isNull);
    expect(service.parseWeight('.'), isNull);
  });
}
