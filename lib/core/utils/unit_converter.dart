class UnitConverter {
  static const double _kgToLbsMultiplier = 2.20462;
  static const double _cmToFtMultiplier = 0.0328084;
  static const double _cmToInchMultiplier = 0.393701;

  static double kgToLbs(double kg) => kg * _kgToLbsMultiplier;
  static double lbsToKg(double lbs) => lbs / _kgToLbsMultiplier;

  static double cmToInches(double cm) => cm * _cmToInchMultiplier;
  static double inchesToCm(double inches) => inches / _cmToInchMultiplier;

  static double cmToFeet(double cm) => cm * _cmToFtMultiplier;
  static double feetToCm(double feet) => feet / _cmToFtMultiplier;

  static HeightImperial cmToFeetAndInches(double cm) {
    final totalInches = cmToInches(cm);
    final feet = (totalInches / 12).floor();
    final remainingInches = (totalInches % 12).round();
    return HeightImperial(feet: feet, inches: remainingInches);
  }

  static double feetAndInchesToCm(int feet, int inches) {
    final totalInches = (feet * 12) + inches;
    return inchesToCm(totalInches.toDouble());
  }

  static String formatWeight(double kg, bool isMetric) {
    if (isMetric) {
      return '${kg.toStringAsFixed(1)} kg';
    } else {
      final lbs = kgToLbs(kg);
      return '${lbs.toStringAsFixed(1)} lbs';
    }
  }

  static String formatHeight(double cm, bool isMetric) {
    if (isMetric) {
      return '${cm.toStringAsFixed(0)} cm';
    } else {
      final imperial = cmToFeetAndInches(cm);
      return "${imperial.feet}' ${imperial.inches}\"";
    }
  }

  static bool isValidWeight(double weight, bool isMetric) {
    if (isMetric) {
      return weight >= 20 && weight <= 300; // kg
    } else {
      return weight >= 44 && weight <= 661; // lbs (20-300 kg equivalent)
    }
  }

  static bool isValidHeight(double height, bool isMetric) {
    if (isMetric) {
      return height >= 100 && height <= 250; // cm
    } else {
      return height >= 39 && height <= 98; // inches (~100-250 cm equivalent)
    }
  }

  static String getWeightUnit(bool isMetric) => isMetric ? 'kg' : 'lbs';
  static String getHeightUnit(bool isMetric) => isMetric ? 'cm' : 'ft/in';

  static double getMinWeight(bool isMetric) => isMetric ? 20 : 44;
  static double getMaxWeight(bool isMetric) => isMetric ? 300 : 661;
  
  static double getMinHeight(bool isMetric) => isMetric ? 100 : 39;
  static double getMaxHeight(bool isMetric) => isMetric ? 250 : 98;
}

class HeightImperial {
  final int feet;
  final int inches;

  HeightImperial({required this.feet, required this.inches});

  @override
  String toString() => "$feet' $inches\"";

  double get totalInches => (feet * 12) + inches.toDouble();
}