import '../config/defaults.dart';

/// Service for handling unit conversions between metric and imperial systems
/// Provides methods for weight, height, and validation conversions
class UnitConversionService {
  // Weight conversions
  
  /// Convert weight from kilograms to pounds
  static double kgToLbs(double kg) => kg * AppDefaults.kgToLbsMultiplier;
  
  /// Convert weight from pounds to kilograms
  static double lbsToKg(double lbs) => lbs / AppDefaults.kgToLbsMultiplier;
  
  // Height conversions
  
  /// Convert height from centimeters to inches
  static double cmToInches(double cm) => cm * AppDefaults.cmToInchMultiplier;
  
  /// Convert height from inches to centimeters
  static double inchesToCm(double inches) => inches / AppDefaults.cmToInchMultiplier;
  
  /// Convert height from centimeters to feet
  static double cmToFeet(double cm) => cm * AppDefaults.cmToFtMultiplier;
  
  /// Convert height from feet to centimeters
  static double feetToCm(double feet) => feet / AppDefaults.cmToFtMultiplier;
  
  /// Convert centimeters to feet and inches
  static HeightImperial cmToFeetAndInches(double cm) {
    final totalInches = cmToInches(cm);
    final feet = (totalInches / AppDefaults.inchesPerFoot).floor();
    final remainingInches = (totalInches % AppDefaults.inchesPerFoot).round();
    return HeightImperial(feet: feet, inches: remainingInches);
  }
  
  /// Convert feet and inches to centimeters
  static double feetAndInchesToCm(int feet, int inches) {
    final totalInches = (feet * AppDefaults.inchesPerFoot) + inches;
    return inchesToCm(totalInches.toDouble());
  }
  
  // Formatting methods
  
  /// Format weight for display with proper units
  static String formatWeight(double kg, bool isMetric) {
    if (isMetric) {
      return '${kg.toStringAsFixed(AppDefaults.weightDecimalPlaces)} kg';
    } else {
      final lbs = kgToLbs(kg);
      return '${lbs.toStringAsFixed(AppDefaults.weightDecimalPlaces)} lbs';
    }
  }
  
  /// Format height for display with proper units
  static String formatHeight(double cm, bool isMetric) {
    if (isMetric) {
      return '${cm.toStringAsFixed(AppDefaults.heightDecimalPlaces)} cm';
    } else {
      final imperial = cmToFeetAndInches(cm);
      return "${imperial.feet}' ${imperial.inches}\"";
    }
  }
  
  // Validation methods
  
  /// Check if weight is within valid range
  static bool isValidWeight(double weight, bool isMetric) {
    if (isMetric) {
      return weight >= AppDefaults.minWeightKg && weight <= AppDefaults.maxWeightKg;
    } else {
      return weight >= AppDefaults.minWeightLbs && weight <= AppDefaults.maxWeightLbs;
    }
  }
  
  /// Check if height is within valid range
  static bool isValidHeight(double height, bool isMetric) {
    if (isMetric) {
      return height >= AppDefaults.minHeightCm && height <= AppDefaults.maxHeightCm;
    } else {
      return height >= AppDefaults.minHeightInches && height <= AppDefaults.maxHeightInches;
    }
  }
  
  // Unit accessors
  
  /// Get weight unit string
  static String getWeightUnit(bool isMetric) => isMetric ? 'kg' : 'lbs';
  
  /// Get height unit string
  static String getHeightUnit(bool isMetric) => isMetric ? 'cm' : 'ft/in';
  
  /// Get minimum weight for validation
  static double getMinWeight(bool isMetric) => 
      isMetric ? AppDefaults.minWeightKg : AppDefaults.minWeightLbs;
  
  /// Get maximum weight for validation
  static double getMaxWeight(bool isMetric) => 
      isMetric ? AppDefaults.maxWeightKg : AppDefaults.maxWeightLbs;
  
  /// Get minimum height for validation
  static double getMinHeight(bool isMetric) => 
      isMetric ? AppDefaults.minHeightCm : AppDefaults.minHeightInches;
  
  /// Get maximum height for validation
  static double getMaxHeight(bool isMetric) => 
      isMetric ? AppDefaults.maxHeightCm : AppDefaults.maxHeightInches;
  
  // Range helpers
  
  /// Get weight validation range as formatted string
  static String getWeightRange(bool isMetric) {
    final min = getMinWeight(isMetric);
    final max = getMaxWeight(isMetric);
    final unit = getWeightUnit(isMetric);
    return '${min.toStringAsFixed(0)} - ${max.toStringAsFixed(0)} $unit';
  }
  
  /// Get height validation range as formatted string
  static String getHeightRange(bool isMetric) {
    final min = getMinHeight(isMetric);
    final max = getMaxHeight(isMetric);
    
    if (isMetric) {
      return '${min.toStringAsFixed(0)} - ${max.toStringAsFixed(0)} cm';
    } else {
      final minImperial = cmToFeetAndInches(AppDefaults.minHeightCm);
      final maxImperial = cmToFeetAndInches(AppDefaults.maxHeightCm);
      return "${minImperial.feet}'${minImperial.inches}\" - ${maxImperial.feet}'${maxImperial.inches}\"";
    }
  }
  
  // Private constructor to prevent instantiation
  const UnitConversionService._();
}

/// Data class for imperial height representation
class HeightImperial {
  final int feet;
  final int inches;
  
  const HeightImperial({required this.feet, required this.inches});
  
  /// Get total inches for calculations
  double get totalInches => (feet * AppDefaults.inchesPerFoot) + inches.toDouble();
  
  @override
  String toString() => "$feet' $inches\"";
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HeightImperial &&
          runtimeType == other.runtimeType &&
          feet == other.feet &&
          inches == other.inches;
  
  @override
  int get hashCode => feet.hashCode ^ inches.hashCode;
}