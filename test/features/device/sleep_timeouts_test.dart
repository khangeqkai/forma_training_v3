import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/constants/gesture_profiles.dart';

void main() {
  test('a device value outside the options is added, not replaced', () {
    final items = SleepTimeouts.itemsWith(2);
    expect(items.where((o) => o.value == 2), hasLength(1));
    expect(items.first.value, 2);
    expect(items.length, SleepTimeouts.options.length + 1);
  });

  test('a device value in the options changes nothing', () {
    expect(SleepTimeouts.itemsWith(10), SleepTimeouts.options);
    expect(SleepTimeouts.itemsWith(null), SleepTimeouts.options);
  });
}
