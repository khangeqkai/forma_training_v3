import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/repetition_entity.dart';

class RepetitionDetails {
  final int durationSeconds;
  final double? targetLoad; // null for rest

  RepetitionDetails({
    required this.durationSeconds,
    this.targetLoad,
  });
}

class RepetitionDetailDialog extends StatefulWidget {
  final RepetitionType type;
  final bool isPercentageMode; // true for %MaxPull or %TodaysMaxPull
  final String targetLoadLabel; // "Target Load (%)" or "Target Load (kg)"
  final int? initialDuration; // For editing existing repetition
  final double? initialTargetLoad; // For editing existing repetition

  const RepetitionDetailDialog({
    super.key,
    required this.type,
    required this.isPercentageMode,
    required this.targetLoadLabel,
    this.initialDuration,
    this.initialTargetLoad,
  });

  @override
  State<RepetitionDetailDialog> createState() => _RepetitionDetailDialogState();
}

class _RepetitionDetailDialogState extends State<RepetitionDetailDialog> {
  late FixedExtentScrollController _durationController;
  late FixedExtentScrollController _targetLoadController;
  late int _currentDuration;
  late double _currentTargetLoad;

  @override
  void initState() {
    super.initState();

    // Set default values
    _currentDuration = widget.initialDuration ?? 5; // Default 5 seconds

    // Initial scroll-wheel position only (not a saved target): an existing
    // repetition opens on its stored value; a brand-new one opens on a neutral
    // starting index the user scrolls from. This is distinct from the
    // NO-FALLBACK policy, which forbids substituting a fabricated value for
    // real data that is missing — here the user is actively choosing the value,
    // and whatever is shown is only persisted once they confirm with Save.
    if (widget.type != RepetitionType.rest) {
      if (widget.isPercentageMode) {
        _currentTargetLoad = widget.initialTargetLoad ?? 50.0; // % wheel start
      } else {
        _currentTargetLoad = widget.initialTargetLoad ?? 1.0; // kg wheel start
      }
    } else {
      _currentTargetLoad = 0.0; // Not used for rest
    }

    // Calculate initial scroll positions
    // Duration: 1-300 seconds
    int durationIndex = (_currentDuration - 1).clamp(0, 299);
    _durationController = FixedExtentScrollController(initialItem: durationIndex);

    // Target load
    if (widget.type != RepetitionType.rest) {
      int targetLoadIndex = 0;
      if (widget.isPercentageMode) {
        // Percentage: 1-200%
        targetLoadIndex = (_currentTargetLoad - 1).clamp(0, 199).toInt();
      } else {
        // Manual kg: 1-200kg
        targetLoadIndex = (_currentTargetLoad - 1).clamp(0, 199).toInt();
      }
      _targetLoadController = FixedExtentScrollController(initialItem: targetLoadIndex);
    } else {
      _targetLoadController = FixedExtentScrollController(initialItem: 0);
    }
  }

  @override
  void dispose() {
    _durationController.dispose();
    _targetLoadController.dispose();
    super.dispose();
  }

  void _handleSave() {
    Navigator.of(context).pop(RepetitionDetails(
      durationSeconds: _currentDuration,
      targetLoad: widget.type != RepetitionType.rest ? _currentTargetLoad : null,
    ));
  }

  String _getTitle() {
    switch (widget.type) {
      case RepetitionType.left:
        return 'Left Hand Details';
      case RepetitionType.right:
        return 'Right Hand Details';
      case RepetitionType.rest:
        return 'Rest Period Details';
    }
  }


  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final bottomPadding = mediaQuery.padding.bottom;
    final topPadding = mediaQuery.padding.top;

    // Calculate modal height dynamically - ensure it doesn't exceed screen bounds
    final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
    final modalHeight = (430 + bottomPadding).clamp(350.0, maxModalHeight);

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: bottomPadding + ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        ),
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
                      _getTitle(),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                    ),
                  ),
                  // Pickers
                  Expanded(
                    child: widget.type == RepetitionType.rest
                        ? _buildSingleColumnPicker(colorScheme)
                        : _buildTwoColumnPickers(colorScheme),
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
                        onPressed: _handleSave,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'continue',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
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
      ),
    );
  }

  Widget _buildSingleColumnPicker(ColorScheme colorScheme) {
    return CupertinoPicker(
      scrollController: _durationController,
      itemExtent: 44,
      onSelectedItemChanged: (index) {
        HapticFeedback.selectionClick();
        setState(() {
          _currentDuration = index + 1;
        });
      },
      children: List.generate(
        300, // 1-300 seconds
        (index) {
          return Center(
            child: Text(
              '${index + 1}s',
              style: TextStyle(color: colorScheme.onSurface),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTwoColumnPickers(ColorScheme colorScheme) {
    return Row(
      children: [
        // Duration Picker
        Expanded(
          child: CupertinoPicker(
            scrollController: _durationController,
            itemExtent: 44,
            onSelectedItemChanged: (index) {
              HapticFeedback.selectionClick();
              setState(() {
                _currentDuration = index + 1;
              });
            },
            children: List.generate(
              300, // 1-300 seconds
              (index) {
                return Center(
                  child: Text(
                    '${index + 1}s',
                    style: TextStyle(color: colorScheme.onSurface),
                  ),
                );
              },
            ),
          ),
        ),
        // Target Load Picker
        Expanded(
          child: CupertinoPicker(
            scrollController: _targetLoadController,
            itemExtent: 44,
            onSelectedItemChanged: (index) {
              HapticFeedback.selectionClick();
              setState(() {
                _currentTargetLoad = (index + 1).toDouble();
              });
            },
            children: List.generate(
              200, // 1-200% or 1-200kg
              (index) {
                return Center(
                  child: Text(
                    widget.isPercentageMode ? '${index + 1}%' : '${index + 1}kg',
                    style: TextStyle(color: colorScheme.onSurface),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
