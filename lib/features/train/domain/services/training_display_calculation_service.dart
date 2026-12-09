import 'package:flutter/material.dart';
import '../entities/training_display_state_entity.dart';

/// Service for calculating display-related values for training states
class TrainingDisplayCalculationService {
  /// Calculate text width for proper centering
  double calculateTextWidth({
    required BuildContext context,
    required String text,
    required bool isMetric,
    double baseFontSize = 70.0,
  }) {
    final fontSize = _getFontSize(isMetric: isMetric, baseFontSize: baseFontSize);
    
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    return textPainter.width;
  }
  
  /// Calculate range-based FIXED positioning that prevents KG/LBS movement
  DisplayPositioning calculateCenteredPositioning({
    required BuildContext context,
    required String valueText,
    required String unitText,
    required bool isMetric,
    double baseFontSize = 70.0,
    double spacing = 16.0,
  }) {
    // Parse the current value to determine its digit range
    final currentValue = double.tryParse(valueText) ?? 0.0;
    
    // Determine the max width string for this value's range  
    final maxWidthString = _getMaxWidthStringForValue(currentValue, isMetric);
    
    // Calculate the total block width based on maximum possible content for this range
    final totalBlockWidth = calculateTextWidth(
      context: context,
      text: maxWidthString,
      isMetric: isMetric,
      baseFontSize: baseFontSize,
    );
    
    // Calculate unit width
    final unitWidth = calculateTextWidth(
      context: context,
      text: unitText,
      isMetric: isMetric,
      baseFontSize: baseFontSize,
    );
    
    // Unit position: FIXED at right edge of the centered total block
    final unitOffset = (totalBlockWidth / 2) - (unitWidth / 2);
    
    // Number position: FIXED so that the number + spacing doesn't overlap with unit
    // Position number at left side of the total block, leaving space for spacing and unit
    final numberOffset = -(totalBlockWidth / 2) + (calculateTextWidth(
      context: context,
      text: _getMaxNumberStringForValue(currentValue),
      isMetric: isMetric,
      baseFontSize: baseFontSize,
    ) / 2);
    
    return DisplayPositioning(
      numberOffset: numberOffset,
      unitOffset: unitOffset,
      totalWidth: totalBlockWidth,
      fontSize: _getFontSize(isMetric: isMetric, baseFontSize: baseFontSize),
    );
  }
  
  /// Get the maximum number string (without units) for the current value's range
  String _getMaxNumberStringForValue(double value) {
    final integerPart = value.floor();
    
    if (integerPart < 10) {
      return "9.9";
    } else if (integerPart < 100) {
      return "99.9";
    } else if (integerPart < 1000) {
      return "999.9";
    } else {
      return "9999.9";
    }
  }
  
  /// Get the maximum width string for the current value's range to ensure fixed positioning
  String _getMaxWidthStringForValue(double value, bool isMetric) {
    final integerPart = value.floor();
    final unitLabel = isMetric ? 'KG' : 'LBS';
    
    if (integerPart < 10) {
      // Range 0.0 - 9.9: Maximum width is "9.9 KG" or "9.9 LBS"
      return "9.9 $unitLabel";
    } else if (integerPart < 100) {
      // Range 10.0 - 99.9: Maximum width is "99.9 KG" or "99.9 LBS"
      return "99.9 $unitLabel";
    } else if (integerPart < 1000) {
      // Range 100.0 - 999.9: Maximum width is "999.9 KG" or "999.9 LBS"
      return "999.9 $unitLabel";
    } else {
      // Range 1000.0+: Maximum width is "9999.9 KG" or "9999.9 LBS"
      return "9999.9 $unitLabel";
    }
  }
  
  
  /// Get appropriate font size based on unit system
  double _getFontSize({
    required bool isMetric,
    required double baseFontSize,
  }) {
    // Imperial units use smaller font size to prevent overflow
    return isMetric ? baseFontSize : (baseFontSize - 8);
  }
  
  /// Convert force value to appropriate units for display
  double convertForDisplay({
    required double valueInKg,
    required bool isMetric,
  }) {
    if (isMetric) {
      return valueInKg;
    } else {
      // Convert kg to lbs: 1 kg = 2.20462 lbs
      return valueInKg * 2.20462;
    }
  }
  
  /// Get unit label based on preference
  String getUnitLabel({
    required bool isMetric,
    TrainingDisplayState state = TrainingDisplayState.activeReading,
  }) {
    return switch (state) {
      TrainingDisplayState.activeReading ||
      TrainingDisplayState.maxAchieved => isMetric ? 'KG' : 'LBS',
      TrainingDisplayState.restTimer ||
      TrainingDisplayState.recovery => 's',
      _ => '',
    };
  }
  
  /// Get display text for a given state and data
  String getDisplayText({
    required TrainingDisplayEntity displayEntity,
    required bool isMetric,
  }) {
    return switch (displayEntity.state) {
      TrainingDisplayState.pull => 'PULL',
      TrainingDisplayState.activeReading => _getValueText(
        displayEntity.displayValue ?? 0.0,
        isMetric,
      ),
      TrainingDisplayState.taring => 'TARING...',
      TrainingDisplayState.hold => 'HOLD ${displayEntity.timeValue ?? 0}',
      TrainingDisplayState.maxAchieved => 'Max: ${_getValueText(
        displayEntity.displayValue ?? 0.0,
        isMetric,
      )}',
      TrainingDisplayState.restTimer => 'Rest: ${displayEntity.timeValue ?? 0}',
      TrainingDisplayState.recovery => 'Recovery: ${displayEntity.timeValue ?? 0}',
      TrainingDisplayState.completed => 'Complete',
    };
  }
  
  String _getValueText(double valueInKg, bool isMetric) {
    final displayValue = convertForDisplay(
      valueInKg: valueInKg,
      isMetric: isMetric,
    );
    return displayValue.toStringAsFixed(1);
  }
}

/// Data class for display positioning calculations
class DisplayPositioning {
  final double numberOffset;
  final double unitOffset;
  final double totalWidth;
  final double fontSize;
  
  const DisplayPositioning({
    required this.numberOffset,
    required this.unitOffset,
    required this.totalWidth,
    required this.fontSize,
  });
}