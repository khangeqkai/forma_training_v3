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
  static double inchesToCm(double inches) =>
      inches / AppDefaults.cmToInchMultiplier;

  /// Convert height from centimeters to feet
  static double cmToFeet(double cm) => cm * AppDefaults.cmToFtMultiplier;

  /// Convert height from feet to centimeters
  static double feetToCm(double feet) => feet / AppDefaults.cmToFtMultiplier;

  /// Convert centimeters to feet and inches
  static HeightImperial cmToFeetAndInches(double cm) {
    // Round to whole inches first so 11.5" carries into the next foot instead
    // of producing 12 remaining inches (e.g. 5' 12").
    final totalInches = cmToInches(cm).round();
    final feet = totalInches ~/ AppDefaults.inchesPerFoot;
    final remainingInches = totalInches % AppDefaults.inchesPerFoot;
    return HeightImperial(feet: feet, inches: remainingInches);
  }

  /// Convert feet and inches to centimeters
  static double feetAndInchesToCm(int feet, int inches) {
    final totalInches = (feet * AppDefaults.inchesPerFoot) + inches;
    return inchesToCm(totalInches.toDouble());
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
  double get totalInches =>
      (feet * AppDefaults.inchesPerFoot) + inches.toDouble();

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
