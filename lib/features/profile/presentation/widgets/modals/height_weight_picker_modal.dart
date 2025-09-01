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
  final Function(double) onHeightChanged;
  final Function(double) onWeightChanged;

  const HeightWeightPickerModal({
    super.key,
    this.initialHeight,
    this.initialWeight,
    required this.onHeightChanged,
    required this.onWeightChanged,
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

  @override
  void initState() {
    super.initState();

    // Set default values if none provided
    _currentHeight = widget.initialHeight ?? 170.0; // Default height in cm
    _currentWeight = widget.initialWeight ?? 70.0; // Default weight in kg

    // Calculate initial scroll positions
    int heightIndex = 0;
    int weightIndex = 0;

    // Only set non-zero initial positions if we have initial values
    if (widget.initialHeight != null || widget.initialWeight != null) {
      // Height: 100-250cm
      heightIndex = (_currentHeight - 100).clamp(0, 150).toInt();
      // Weight: 30-300kg
      weightIndex = (_currentWeight - 30).clamp(0, 270).toInt();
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
                // Height and Weight Pickers
                Expanded(
                  child: Row(
                    children: [
                      // Height Picker
                      Expanded(
                        child: CupertinoPicker(
                          key: const ValueKey('height_picker_metric'),
                          scrollController: _heightController,
                          itemExtent: 44,
                          onSelectedItemChanged: (index) {
                            final height = 100.0 + index;
                            setState(() {
                              _currentHeight = height;
                            });
                            widget.onHeightChanged(height);
                          },
                          children: List.generate(
                            151, // 100-250cm
                            (index) {
                              return Center(
                                child: Text(
                                  '${100 + index} cm',
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      // Weight Picker
                      Expanded(
                        child: CupertinoPicker(
                          key: const ValueKey('weight_picker_metric'),
                          scrollController: _weightController,
                          itemExtent: 44,
                          onSelectedItemChanged: (index) {
                            final weight = 30.0 + index;
                            setState(() {
                              _currentWeight = weight;
                            });
                            widget.onWeightChanged(weight);
                          },
                          children: List.generate(
                            271, // 30-300kg
                            (index) {
                              return Center(
                                child: Text(
                                  '${30 + index} kg',
                                  style: TextStyle(color: colorScheme.onSurface),
                                ),
                              );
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


  /// Shows the height weight picker modal
}
