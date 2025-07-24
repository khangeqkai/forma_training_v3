import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/theme/spacing.dart';

class HeightWeightPickerModal extends ConsumerStatefulWidget {
  final double? initialHeight;
  final double? initialWeight;
  final bool isMetric;
  final Function(double) onHeightChanged;
  final Function(double) onWeightChanged;
  final VoidCallback onToggleUnits;

  const HeightWeightPickerModal({
    super.key,
    this.initialHeight,
    this.initialWeight,
    required this.isMetric,
    required this.onHeightChanged,
    required this.onWeightChanged,
    required this.onToggleUnits,
  });

  @override
  ConsumerState<HeightWeightPickerModal> createState() =>
      _HeightWeightPickerModalState();
}

class _HeightWeightPickerModalState
    extends ConsumerState<HeightWeightPickerModal> {
  late FixedExtentScrollController _heightController;
  late FixedExtentScrollController _weightController;
  late double _currentHeight;
  late double _currentWeight;
  late bool _isMetric;

  @override
  void initState() {
    super.initState();

    // Set default values if none provided
    _currentHeight = widget.initialHeight ?? 170.0; // Default height in cm
    _currentWeight = widget.initialWeight ?? 70.0; // Default weight in kg
    _isMetric = widget.isMetric;

    // Calculate initial scroll positions
    int heightIndex = 0;
    int weightIndex = 0;

    // Only set non-zero initial positions if we have initial values
    if (widget.initialHeight != null || widget.initialWeight != null) {
      if (_isMetric) {
        // Height: 100-250cm
        heightIndex = (_currentHeight - 100).clamp(0, 150).toInt();
        // Weight: 30-300kg
        weightIndex = (_currentWeight - 30).clamp(0, 270).toInt();
      } else {
        // Height: Convert cm to total inches, then adjust for 4'0" start
        final totalInches = (_currentHeight / 2.54).round();
        heightIndex = (totalInches - 48).clamp(0, 42);
        // Weight: Convert kg to lbs, then adjust for 66lbs start
        final weightLbs = (_currentWeight * 2.205).round();
        weightIndex = (weightLbs - 66).clamp(0, 595);
      }
    }

    _heightController = FixedExtentScrollController(initialItem: heightIndex);
    _weightController = FixedExtentScrollController(initialItem: weightIndex);
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final bottomPadding = mediaQuery.padding.bottom;
    final topPadding = mediaQuery.padding.top;

    // Calculate modal height dynamically - ensure it doesn't exceed screen bounds
    // Leave space for: top safe area + some margin + bottom safe area + margin
    final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
    final modalHeight = (430 + bottomPadding).clamp(350.0, maxModalHeight);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            height: modalHeight,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colorScheme.surface.withValues(alpha: 0.5),
                  colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                ],
              ),
              borderRadius: BorderRadius.circular(25),
              border: GradientBoxBorder(
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary,
                    colorScheme.secondaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                // Header with title
                Container(
                  height: ResponsiveUtils.responsiveSpacing(context, 60),
                  padding: EdgeInsets.only(
                    top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                  ),
                  child: Text(
                    'Select height & weight',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                  ),
                ),
                // Unit Toggle
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                  child: Center(
                    child: _buildCustomToggle(_isMetric),
                  ),
                ),
                // Height and Weight Pickers
                Expanded(
                  child: Row(
                    children: [
                      // Height Picker
                      Expanded(
                        child: CupertinoPicker(
                          key: ValueKey(
                              'height_picker_${_isMetric ? 'metric' : 'imperial'}'),
                          scrollController: _heightController,
                          itemExtent: 44,
                          onSelectedItemChanged: (index) {
                            if (_isMetric) {
                              final height = 100.0 + index;
                              setState(() {
                                _currentHeight = height;
                              });
                              widget.onHeightChanged(height);
                            } else {
                              final totalInches = 48 + index; // 4'0" to 7'6"
                              final heightCm = totalInches * 2.54;
                              setState(() {
                                _currentHeight = heightCm;
                              });
                              widget.onHeightChanged(heightCm);
                            }
                          },
                          children: List.generate(
                            _isMetric ? 151 : 43, // 100-250cm or 4'0" to 7'6"
                            (index) {
                              if (_isMetric) {
                                return Center(
                                  child: Text(
                                    '${100 + index} cm',
                                    style: TextStyle(color: colorScheme.onSurface),
                                  ),
                                );
                              } else {
                                final totalInches = 48 + index;
                                final feet = totalInches ~/ 12;
                                final inches = totalInches % 12;
                                return Center(
                                  child: Text(
                                    '$feet\'$inches"',
                                    style: TextStyle(color: colorScheme.onSurface),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                      // Weight Picker
                      Expanded(
                        child: CupertinoPicker(
                          key: ValueKey(
                              'weight_picker_${_isMetric ? 'metric' : 'imperial'}'),
                          scrollController: _weightController,
                          itemExtent: 44,
                          onSelectedItemChanged: (index) {
                            if (_isMetric) {
                              final weight = 30.0 + index;
                              setState(() {
                                _currentWeight = weight;
                              });
                              widget.onWeightChanged(weight);
                            } else {
                              final weightLbs = 66 + index; // 66-661 lbs
                              final weightKg = weightLbs / 2.205;
                              setState(() {
                                _currentWeight = weightKg;
                              });
                              widget.onWeightChanged(weightKg);
                            }
                          },
                          children: List.generate(
                            _isMetric ? 271 : 596, // 30-300kg or 66-661lbs
                            (index) {
                              if (_isMetric) {
                                return Center(
                                  child: Text(
                                    '${30 + index} kg',
                                    style: TextStyle(color: colorScheme.onSurface),
                                  ),
                                );
                              } else {
                                return Center(
                                  child: Text(
                                    '${66 + index} lbs',
                                    style: TextStyle(color: colorScheme.onSurface),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Continue button
                Container(
                  height: ResponsiveUtils.responsiveSpacing(context, 60),
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'continue',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                  fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 15) *
                                      ResponsiveUtils.responsiveFontScale(context),
                                ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCustomToggle(bool isMetric) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Metric label (left)
        Text(
          'metric',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: (Theme.of(context).textTheme.bodyLarge?.fontSize ?? 16) *
                    ResponsiveUtils.responsiveFontScale(context),
              ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 16)),
        // Toggle switch
        GestureDetector(
          onTap: () {
            setState(() {
              _isMetric = !_isMetric;
            });
            widget.onToggleUnits();
            _updateScrollPositions();
          },
          child: Container(
            width: ResponsiveUtils.responsiveSpacing(context, 50),
            height: ResponsiveUtils.responsiveSpacing(context, 28),
            decoration: BoxDecoration(
              color: colorScheme.outline,
              borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveSpacing(context, 14)),
            ),
            child: Stack(
              children: [
                // Sliding circle
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  left: isMetric ? 2 : 22,
                  top: 2,
                  child: Container(
                    width: ResponsiveUtils.responsiveSpacing(context, 24),
                    height: ResponsiveUtils.responsiveSpacing(context, 24),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveSpacing(context, 12)),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.2),
                          blurRadius: ResponsiveUtils.responsiveSpacing(context, 4),
                          offset: Offset(0, ResponsiveUtils.responsiveSpacing(context, 2)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 16)),
        // Imperial label (right)
        Text(
          'imperial',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: (Theme.of(context).textTheme.bodyLarge?.fontSize ?? 16) *
                    ResponsiveUtils.responsiveFontScale(context),
              ),
        ),
      ],
    );
  }

  void _updateScrollPositions() {
    // Reset both columns to first index when switching units
    _heightController.animateToItem(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    _weightController.animateToItem(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );

    // Update the values to match the first index
    if (_isMetric) {
      _currentHeight = 100.0; // First value in metric height
      _currentWeight = 30.0; // First value in metric weight
      widget.onHeightChanged(_currentHeight);
      widget.onWeightChanged(_currentWeight);
    } else {
      // 4'0" = 48 inches = 121.92 cm
      _currentHeight = 48 * 2.54;
      // 66 lbs = 29.94 kg
      _currentWeight = 66 / 2.205;
      widget.onHeightChanged(_currentHeight);
      widget.onWeightChanged(_currentWeight);
    }
  }

  /// Shows the height weight picker modal
}
