import 'package:flutter/foundation.dart';

/// Service for parsing BLE configuration response strings
class BleConfigParserService {
  /// Parse sleep time string (e.g., "Sleep time: 3 minutes (hex: 03)")
  static double? parseSleepTimeString(String value) {
    final regex = RegExp(r'Sleep time: (\d+) minutes');
    final match = regex.firstMatch(value);
    if (match != null) {
      return double.tryParse(match.group(1)!);
    }
    return null;
  }

  /// Parse gesture configuration string
  /// Need to see the actual format from logs first, will update based on device response
  static Map<String, dynamic>? parseGestureConfigString(String value) {
    // For now, return null to see the actual format in logs
    // Will implement proper parsing once we see the device response format
    debugPrint('🔧 [ConfigParser] Gesture config format: $value');
    return null;
  }

  /// Parse hall sensor configuration string
  /// Format: "Hall sensor config: Left=1.795V, Right=1.800V, Debounce=50ms, Enabled=true, Trigger=voltage>threshold (hex: ...)"
  static Map<String, dynamic>? parseHallSensorString(String value) {
    try {
      final leftRegex = RegExp(r'Left=([0-9.]+)V');
      final rightRegex = RegExp(r'Right=([0-9.]+)V');
      final debounceRegex = RegExp(r'Debounce=(\d+)ms');
      final enabledRegex = RegExp(r'Enabled=(true|false)');
      final triggerRegex = RegExp(r'Trigger=voltage([<>])threshold');

      final leftMatch = leftRegex.firstMatch(value);
      final rightMatch = rightRegex.firstMatch(value);
      final debounceMatch = debounceRegex.firstMatch(value);
      final enabledMatch = enabledRegex.firstMatch(value);
      final triggerMatch = triggerRegex.firstMatch(value);

      if (leftMatch != null && rightMatch != null && debounceMatch != null && 
          enabledMatch != null && triggerMatch != null) {
        return {
          'left': double.parse(leftMatch.group(1)!),
          'right': double.parse(rightMatch.group(1)!),
          'debounce': double.parse(debounceMatch.group(1)!),
          'enabled': enabledMatch.group(1)! == 'true',
          'trigger_direction': triggerMatch.group(1)! == '<', // true for <, false for >
        };
      }
    } catch (e) {
      debugPrint('🔧 [ConfigParser] Error parsing hall sensor string: $e');
    }
    return null;
  }
}