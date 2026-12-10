import 'dart:convert';
import 'dart:typed_data';
import '../../core/ble_constants.dart';

/// Utility class for formatting BLE characteristic data
class BleDataFormatter {
  /// Format characteristic value based on its type and UUID
  String formatCharacteristicValue(String uuid, List<int> data) {
    if (data.isEmpty) return 'Empty';

    final upperUuid = uuid.toUpperCase();
    final hexValue = _bytesToHex(data);

    switch (upperUuid) {
      // Device Information Service - String characteristics
      case '2A25': // Serial Number String
      case '2A26': // Firmware Revision String
      case '2A28': // Software Revision String
      case '2A29': // Manufacturer Name String
        final stringValue = _decodeString(data);
        return stringValue.isNotEmpty
            ? '$stringValue (hex: $hexValue)'
            : 'hex: $hexValue';

      // Device Name (Generic Access)
      case '2A00': // Device Name
        final stringValue = _decodeString(data);
        return stringValue.isNotEmpty
            ? '$stringValue (hex: $hexValue)'
            : 'hex: $hexValue';

      // Battery Level
      case '2A19': // Battery Level
        if (data.isNotEmpty) {
          return '${data[0]}% (hex: $hexValue)';
        }
        return 'hex: $hexValue';

      // System ID
      case '2A23': // System ID
        if (data.length >= 8) {
          final manufacturerId = data
              .sublist(0, 3)
              .reversed
              .map((b) => b.toRadixString(16).padLeft(2, '0'))
              .join()
              .toUpperCase();
          final oui = data
              .sublist(5, 8)
              .reversed
              .map((b) => b.toRadixString(16).padLeft(2, '0'))
              .join()
              .toUpperCase();
          return 'Manufacturer: $manufacturerId, OUI: $oui (hex: $hexValue)';
        }
        return 'hex: $hexValue';

      // PnP ID
      case '2A50': // PnP ID
        if (data.length >= 7) {
          final vendorIdSource = data[0] == 1 ? 'Bluetooth SIG' : 'USB IF';
          final vendorId = (data[2] << 8) | data[1];
          final productId = (data[4] << 8) | data[3];
          final productVersion = (data[6] << 8) | data[5];
          return 'Vendor: $vendorId ($vendorIdSource), Product: $productId, Version: $productVersion (hex: $hexValue)';
        }
        return 'hex: $hexValue';

      // Appearance
      case '2A01': // Appearance
        if (data.length >= 2) {
          final appearance = (data[1] << 8) | data[0];
          final category = _getAppearanceCategory(appearance);
          return '$category (code: $appearance, hex: $hexValue)';
        }
        return 'hex: $hexValue';

      // Connection Parameters
      case '2A04': // Peripheral Preferred Connection Parameters
        if (data.length >= 8) {
          final minInterval = ((data[1] << 8) | data[0]) * 1.25;
          final maxInterval = ((data[3] << 8) | data[2]) * 1.25;
          final latency = (data[5] << 8) | data[4];
          final timeout = ((data[7] << 8) | data[6]) * 10;
          return 'Interval: ${minInterval}ms-${maxInterval}ms, Latency: $latency, Timeout: ${timeout}ms (hex: $hexValue)';
        }
        return 'hex: $hexValue';

      // Training mode characteristics (custom Forma)
      case 'C8770637-1739-4677-B3AA-CA4BF61608A7': // Training Mode Control
        if (data.isNotEmpty) {
          final mode = data[0];
          final modeText = mode == 0
              ? 'Training stopped'
              : mode == 1
                  ? 'Training active'
                  : 'Unknown mode';
          return '$modeText (mode: $mode, hex: $hexValue)';
        }
        return 'hex: $hexValue';

      case '00767E89-B02B-487F-B636-9CCBD1E6ACAC': // Training Data Stream
        if (data.length == 4) {
          final buffer = Uint8List.fromList(data).buffer;
          final floatValue = ByteData.view(buffer).getFloat32(0, Endian.little);
          return 'Training data: ${floatValue.toStringAsFixed(2)} (hex: $hexValue)';
        }
        return 'Training data bytes: $hexValue (${data.length} bytes)';

      // Device Management characteristics (custom Forma)
      case '058F4D90-36F5-484F-BF1B-9BD857605EA3': // Name Change
        final stringValue = _decodeString(data);
        return stringValue.isNotEmpty
            ? 'Device name: $stringValue (hex: $hexValue)'
            : 'hex: $hexValue';

      case 'AB27449B-448E-44FD-B587-624890F82B16': // Sleep Time
        if (data.isNotEmpty) {
          final minutes = data[0];
          return 'Sleep time: $minutes minutes (hex: $hexValue)';
        }
        return 'hex: $hexValue';

      // Calibration characteristics (custom Forma)
      case '1D8798DA-5748-4B87-AE2C-02743C2935F1': // Calibration Command
        if (data.isNotEmpty) {
          final command = data[0];
          String commandText;
          switch (command) {
            case 0x01:
              commandText = 'Start Tare';
              break;
            case 0x02:
              commandText = 'Start Weight Calibration';
              if (data.length >= 5) {
                final buffer = Uint8List.fromList(data.sublist(1, 5)).buffer;
                final weight = ByteData.view(buffer).getFloat32(0, Endian.little);
                commandText += ' (${weight.toStringAsFixed(1)}kg)';
              }
              break;
            default:
              commandText = 'Unknown command ($command)';
          }
          return 'Calibration: $commandText (hex: $hexValue)';
        }
        return 'hex: $hexValue';

      case '12B92911-F3D2-4F6F-B23F-406215986291': // Calibration Status
        if (data.isNotEmpty) {
          final status = data[0];
          String statusText;
          switch (status) {
            case 0x01:
              statusText = 'System Idle (ready)';
              break;
            case 0x03:
              statusText = 'Tare in progress';
              break;
            case 0x04:
              statusText = 'Weight calibration in progress';
              break;
            case 0x05:
              statusText = 'Calibration complete';
              break;
            case 0xFF:
              statusText = 'Calibration error';
              break;
            default:
              statusText = 'Unknown status ($status)';
          }
          return 'Status: $statusText (hex: $hexValue)';
        }
        return 'hex: $hexValue';

      case '48C99F3C-833A-4148-8CFF-6938FC08A8F3': // Calibration Data
        if (data.length >= 16) {
          final buffer = Uint8List.fromList(data).buffer;
          final byteData = ByteData.view(buffer);
          
          final zeroOffset = byteData.getInt32(0, Endian.little);
          final calibratedWeight = byteData.getFloat32(4, Endian.little);
          final calibratedRaw = byteData.getInt32(8, Endian.little);
          final calibrationFactor = byteData.getFloat32(12, Endian.little);
          
          return 'Calibration data: Offset=$zeroOffset, Weight=${calibratedWeight.toStringAsFixed(2)}kg, Raw=$calibratedRaw, Factor=${calibrationFactor.toStringAsFixed(6)} (hex: $hexValue)';
        }
        return 'Calibration data: $hexValue (${data.length} bytes)';

      // Configuration characteristics (custom Forma)
      case '66E178E3-58D6-4253-A75B-30A754B1F431': // Gesture Configuration
        if (data.length >= 16) {
          final buffer = Uint8List.fromList(data).buffer;
          final byteData = ByteData.view(buffer);
          
          final thresholdHigh = byteData.getFloat32(0, Endian.little);
          final thresholdLow = byteData.getFloat32(4, Endian.little);
          final minDuration = byteData.getUint16(8, Endian.little);
          final debounceTime = byteData.getUint16(10, Endian.little);
          final timeout = byteData.getUint16(12, Endian.little);
          final enabled = byteData.getUint8(14) == 1;
          
          return 'Gesture config: High=${(thresholdHigh/1000000).toStringAsFixed(1)}M°/s, Low=${(thresholdLow/1000000).toStringAsFixed(1)}M°/s, Duration=${minDuration}ms, Debounce=${debounceTime}ms, Timeout=${timeout}ms, Enabled=$enabled (hex: $hexValue)';
        }
        return 'Gesture config: $hexValue (${data.length} bytes)';

      case 'B6101851-E548-40BC-8EE0-BA6F4A8AE545': // Hall Sensor Configuration
        if (data.length >= 16) {
          final buffer = Uint8List.fromList(data).buffer;
          final byteData = ByteData.view(buffer);
          
          final thresholdLeft = byteData.getFloat32(0, Endian.little);
          final thresholdRight = byteData.getFloat32(4, Endian.little);
          final debounceTime = byteData.getUint16(8, Endian.little);
          final enabled = byteData.getUint8(10) == 1;
          final triggerDirection = byteData.getUint8(11) == 1;
          
          final directionText = triggerDirection ? 'voltage<threshold' : 'voltage>threshold';
          return 'Hall sensor config: Left=${thresholdLeft.toStringAsFixed(3)}V, Right=${thresholdRight.toStringAsFixed(3)}V, Debounce=${debounceTime}ms, Enabled=$enabled, Trigger=$directionText (hex: $hexValue)';
        }
        return 'Hall sensor config: $hexValue (${data.length} bytes)';

      // For all other characteristics, try smart decoding
      default:
        final stringValue = _tryDecodeAsString(data);
        if (stringValue.isNotEmpty) {
          return '$stringValue (hex: $hexValue)';
        }

        // If it's a single byte, show as number
        if (data.length == 1) {
          return '${data[0]} (hex: $hexValue)';
        }

        // If it's a 2-byte value, show as 16-bit number
        if (data.length == 2) {
          final value = (data[1] << 8) | data[0]; // Little endian
          return '$value (hex: $hexValue)';
        }

        // If it's a 4-byte value, show as 32-bit number
        if (data.length == 4) {
          final value = (data[3] << 24) |
              (data[2] << 16) |
              (data[1] << 8) |
              data[0]; // Little endian
          return '$value (hex: $hexValue)';
        }

        return 'hex: $hexValue';
    }
  }

  /// Parse write value for characteristic
  List<int> parseWriteValue(String uuid, String value) {
    final upperUuid = uuid.toUpperCase();

    // Force string encoding for characteristics that expect text data
    // Text goes as UTF-8 (codeUnits would be UTF-16, which the device
    // can't read past ASCII).
    if (_isStringCharacteristic(upperUuid)) {
      final bytes = utf8.encode(value);
      if (upperUuid == BleConstants.nameChangeUuid.toUpperCase() &&
          bytes.length > BleConstants.deviceNameMaxBytes) {
        throw ArgumentError.value(value, 'name',
            'is ${bytes.length} bytes; the device accepts at most ${BleConstants.deviceNameMaxBytes}');
      }
      return bytes;
    }

    // Handle numeric inputs for characteristics that expect numeric values
    if (_isNumericCharacteristic(upperUuid) &&
        value.isNotEmpty &&
        int.tryParse(value) != null) {
      final numericValue = int.parse(value);
      // For values 0-255, send as single byte (common for sleep time, auth status, etc.)
      if (numericValue >= 0 && numericValue <= 255) {
        return [numericValue];
      }
      // For larger values, convert to little-endian bytes
      if (numericValue <= 65535) {
        return [numericValue & 0xFF, (numericValue >> 8) & 0xFF];
      }
    }

    // Try to parse as hex string
    if (value.length % 2 == 0 && RegExp(r'^[0-9A-Fa-f]+$').hasMatch(value)) {
      final bytes = <int>[];
      for (int i = 0; i < value.length; i += 2) {
        final hex = value.substring(i, i + 2);
        bytes.add(int.parse(hex, radix: 16));
      }
      return bytes;
    }

    // Otherwise treat as string (convert to UTF-8 bytes)
    return utf8.encode(value);
  }

  /// Decode string with proper null termination handling
  String _decodeString(List<int> bytes) {
    try {
      final cleanBytes = <int>[];
      for (final byte in bytes) {
        if (byte == 0) break; // Stop at first null terminator
        cleanBytes.add(byte);
      }

      if (cleanBytes.isEmpty) return '';

      final string = String.fromCharCodes(cleanBytes);

      // Check if it contains only printable characters
      if (string.runes.every((rune) => rune >= 32 && rune <= 126)) {
        return string;
      }
    } catch (e) {
      // Ignore decode errors
    }
    return '';
  }

  /// Get appearance category name from appearance code
  String _getAppearanceCategory(int appearance) {
    final category = (appearance >> 6) & 0x3FF;
    switch (category) {
      case 0:
        return 'Unknown';
      case 1:
        return 'Phone';
      case 2:
        return 'Computer';
      case 3:
        return 'Watch';
      case 4:
        return 'Clock';
      case 5:
        return 'Display';
      case 6:
        return 'Remote Control';
      case 7:
        return 'Eye-glasses';
      case 8:
        return 'Tag';
      case 9:
        return 'Keyring';
      case 10:
        return 'Media Player';
      case 11:
        return 'Barcode Scanner';
      case 12:
        return 'Thermometer';
      case 13:
        return 'Heart Rate Sensor';
      case 14:
        return 'Blood Pressure';
      case 15:
        return 'Human Interface Device';
      case 16:
        return 'Glucose Meter';
      case 17:
        return 'Running Walking Sensor';
      case 18:
        return 'Cycling';
      case 19:
        return 'Control Device';
      case 20:
        return 'Network Device';
      case 21:
        return 'Sensor';
      case 22:
        return 'Light Fixtures';
      case 23:
        return 'Fan';
      case 24:
        return 'HVAC';
      case 25:
        return 'Air Conditioning';
      case 26:
        return 'Humidifier';
      case 27:
        return 'Heating';
      case 28:
        return 'Access Control';
      case 29:
        return 'Motorized Device';
      case 30:
        return 'Power Device';
      case 31:
        return 'Light Source';
      default:
        return 'Category $category';
    }
  }

  /// Helper methods for data conversion
  String _bytesToHex(List<int> bytes) {
    if (bytes.isEmpty) return 'Empty';
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();
  }

  String _tryDecodeAsString(List<int> bytes) {
    try {
      final string = String.fromCharCodes(bytes);
      // Check if it contains only printable ASCII characters
      if (string.runes.every((rune) => rune >= 32 && rune <= 126)) {
        return string;
      }
    } catch (e) {
      // Ignore decode errors
    }
    return '';
  }

  /// Check if characteristic expects string data
  bool _isStringCharacteristic(String uuid) {
    switch (uuid) {
      case 'NAMECHANGE': // Name Change - always string
      case '2A00': // Device Name - always string
      case '2A25': // Serial Number String
      case '2A26': // Firmware Revision String
      case '2A28': // Software Revision String
      case '2A29': // Manufacturer Name String
      case '058F4D90-36F5-484F-BF1B-9BD857605EA3': // Name Change (custom Forma)
        return true;
      default:
        return false;
    }
  }

  /// Check if characteristic expects numeric data
  bool _isNumericCharacteristic(String uuid) {
    switch (uuid) {
      case 'SLEEPTIME': // Sleep Time - single byte (1-30)
      case 'C8770637-1739-4677-B3AA-CA4BF61608A7': // Training Mode Control - single byte (0, 1)
      case '2A19': // Battery Level - single byte (0-100)
      case '2A01': // Appearance - 2 bytes
      case 'AB27449B-448E-44FD-B587-624890F82B16': // Sleep Time (custom Forma) - single byte (1-30)
      case '1D8798DA-5748-4B87-AE2C-02743C2935F1': // Calibration Command - binary packet
      case '12B92911-F3D2-4F6F-B23F-406215986291': // Calibration Status - single byte
        return true;
      default:
        return false;
    }
  }
}
