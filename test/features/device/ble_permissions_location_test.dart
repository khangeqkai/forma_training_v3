import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/data/services/ble_permissions_manager.dart';

void main() {
  test('location is needed only on Android 11 and older', () {
    expect(
        BlePermissionsManager.locationRequired(
            isAndroid: true, androidSdkInt: 30),
        isTrue);
    expect(
        BlePermissionsManager.locationRequired(
            isAndroid: true, androidSdkInt: 31),
        isFalse);
    expect(
        BlePermissionsManager.locationRequired(
            isAndroid: true, androidSdkInt: 34),
        isFalse);
  });

  test('location is never needed off Android', () {
    expect(BlePermissionsManager.locationRequired(isAndroid: false), isFalse);
  });

  test('an unknown Android SDK level is an error, not a guess', () {
    expect(() => BlePermissionsManager.locationRequired(isAndroid: true),
        throwsStateError);
  });
}
