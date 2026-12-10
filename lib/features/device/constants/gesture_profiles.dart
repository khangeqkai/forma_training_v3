import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';

/// Gesture sensitivity profiles for user-friendly device configuration
/// Provides three preset configurations: Sensitive, Normal, and Hard
class GestureProfile {
  final String id;
  final String name;
  final String description;
  final String useCase;
  final IconData icon;
  final Color color;
  final double thresholdHigh;
  final double thresholdLow;
  final double minDuration;
  final double debounceTime;
  final double timeout;

  const GestureProfile({
    required this.id,
    required this.name,
    required this.description,
    required this.useCase,
    required this.icon,
    required this.color,
    required this.thresholdHigh,
    required this.thresholdLow,
    required this.minDuration,
    required this.debounceTime,
    required this.timeout,
  });

  /// Convert profile to config map for BLE communication
  Map<String, dynamic> toConfigMap() {
    return {
      'threshold_high': thresholdHigh,
      'threshold_low': thresholdLow,
      'min_duration': minDuration,
      'debounce_time': debounceTime,
      'timeout': timeout,
      'enabled': true,
    };
  }
}

/// Predefined gesture sensitivity profiles
class GestureProfiles {
  static const sensitive = GestureProfile(
    id: 'sensitive',
    name: 'Sensitive',
    description: 'Quick response, detects light movements',
    useCase: 'Ideal for precise, gentle movements',
    icon: Icons.touch_app,
    color: AppColors.gestureGentle,
    thresholdHigh: 1200000.0, // 1.2M deg/sec
    thresholdLow: 1000000.0,  // 1.0M deg/sec
    minDuration: 25.0,        // Same timing as Normal
    debounceTime: 250.0,      // Same timing as Normal
    timeout: 500.0,           // Same timing as Normal
  );

  static const normal = GestureProfile(
    id: 'normal',
    name: 'Normal',
    description: 'Balanced sensitivity for everyday use',
    useCase: 'Recommended for most users',
    icon: Icons.gesture,
    color: AppColors.gestureStandard,
    thresholdHigh: 1800000.0, // 1.8M deg/sec (current default)
    thresholdLow: 1500000.0,  // 1.5M deg/sec (current default)
    minDuration: 25.0,        // 25ms (current default)
    debounceTime: 250.0,      // 250ms (current default)
    timeout: 500.0,           // 500ms (current default)
  );

  static const hard = GestureProfile(
    id: 'hard',
    name: 'Hard',
    description: 'Requires firm, deliberate movements',
    useCase: 'Reduces accidental triggers',
    icon: Icons.fitness_center,
    color: AppColors.gestureFirm,
    thresholdHigh: 2400000.0, // 2.4M deg/sec
    thresholdLow: 2000000.0,  // 2.0M deg/sec
    minDuration: 25.0,        // Same timing as Normal
    debounceTime: 250.0,      // Same timing as Normal
    timeout: 500.0,           // Same timing as Normal
  );

  /// List of all available profiles
  static const List<GestureProfile> all = [
    sensitive,
    normal,
    hard,
  ];

  /// Get profile by ID
  static GestureProfile? getById(String id) {
    try {
      return all.firstWhere((profile) => profile.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get profile that matches current config values (with tolerance)
  static GestureProfile? getByConfig(Map<String, dynamic> config) {
    final thresholdHigh = config['threshold_high']?.toDouble() ?? 0.0;
    final thresholdLow = config['threshold_low']?.toDouble() ?? 0.0;
    
    const tolerance = 100000.0; // 0.1M deg/sec tolerance
    
    for (final profile in all) {
      if ((profile.thresholdHigh - thresholdHigh).abs() <= tolerance &&
          (profile.thresholdLow - thresholdLow).abs() <= tolerance) {
        return profile;
      }
    }
    
    return null; // Custom configuration
  }

  /// Default profile (Normal)
  static const GestureProfile defaultProfile = normal;
}

/// Sleep timeout options for device configuration (3-30 minutes in 1-minute increments)
class SleepTimeouts {
  /// [options] plus the value the device reports when it is not among them,
  /// so the dropdown shows what the device holds instead of failing or
  /// replacing it.
  static List<MapEntry<String, int>> itemsWith(int? deviceValue) {
    if (deviceValue == null || options.any((o) => o.value == deviceValue)) {
      return options;
    }
    final label = '$deviceValue minute${deviceValue == 1 ? '' : 's'}';
    return [MapEntry(label, deviceValue), ...options]
      ..sort((a, b) => a.value.compareTo(b.value));
  }

  static const List<MapEntry<String, int>> options = [
    MapEntry('3 minutes', 3),
    MapEntry('4 minutes', 4),
    MapEntry('5 minutes', 5),
    MapEntry('6 minutes', 6),
    MapEntry('7 minutes', 7),
    MapEntry('8 minutes', 8),
    MapEntry('9 minutes', 9),
    MapEntry('10 minutes', 10),
    MapEntry('11 minutes', 11),
    MapEntry('12 minutes', 12),
    MapEntry('13 minutes', 13),
    MapEntry('14 minutes', 14),
    MapEntry('15 minutes', 15),
    MapEntry('16 minutes', 16),
    MapEntry('17 minutes', 17),
    MapEntry('18 minutes', 18),
    MapEntry('19 minutes', 19),
    MapEntry('20 minutes', 20),
    MapEntry('21 minutes', 21),
    MapEntry('22 minutes', 22),
    MapEntry('23 minutes', 23),
    MapEntry('24 minutes', 24),
    MapEntry('25 minutes', 25),
    MapEntry('26 minutes', 26),
    MapEntry('27 minutes', 27),
    MapEntry('28 minutes', 28),
    MapEntry('29 minutes', 29),
    MapEntry('30 minutes', 30),
  ];

  static String getDisplayText(int minutes) {
    final option = options.where((opt) => opt.value == minutes).firstOrNull;
    return option?.key ?? '$minutes minutes';
  }

  static const int defaultTimeout = 10; // 10 minutes default
}