import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/core/ble_constants.dart';
import 'package:forma_training/features/device/data/services/ble_data_formatter.dart';

void main() {
  final formatter = BleDataFormatter();

  test('a device name is sent as UTF-8', () {
    expect(
      formatter.parseWriteValue(BleConstants.nameChangeUuid, 'Forma#Café'),
      utf8.encode('Forma#Café'),
    );
  });

  test('a name over the device limit is refused', () {
    final name = 'Forma#${'é' * 14}'; // 6 + 28 bytes
    expect(
      () => formatter.parseWriteValue(BleConstants.nameChangeUuid, name),
      throwsArgumentError,
    );
  });
}
