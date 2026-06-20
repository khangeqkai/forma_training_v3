import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/theme/spacing.dart';

/// Height/weight wheel picker.
///
/// DESIGN DECISION — intentional friction, NOT a bug:
/// On a fresh open (no initial values) the wheels are *parked* at 170 cm /
/// 70 kg purely as a neutral starting scroll position. That parked value is
/// deliberately NOT committable — the Confirm button stays disabled ("scroll
/// to set") until the user has actually moved each wheel ([_heightTouched] /
/// [_weightTouched]). Values are written back via [onHeightChanged] /
/// [onWeightChanged] only on an explicit Confirm tap, never live-on-scroll.
/// This is the NO-FALLBACK guarantee: no code path can commit the displayed
/// 170/70 as if the user chose it. Do not "fix" the friction by auto-enabling
/// Confirm — that would reintroduce exactly the fabricated default this design
/// removes.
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

  // Whether the user has deliberately set each value. A wheel that merely shows
  // a starting number does NOT count — we only commit a value the user actually
  // chose (scrolled, or an initial value that was already set). NO-FALLBACK.
  late bool _heightTouched;
  late bool _weightTouched;

  @override
  void initState() {
    super.initState();

    // Show a neutral starting position, but do not treat it as a chosen value.
    _currentHeight = widget.initialHeight ?? 170.0; // Display default (cm)
    _currentWeight = widget.initialWeight ?? 70.0; // Display default (kg)
    _heightTouched = widget.initialHeight != null;
    _weightTouched = widget.initialWeight != null;

    // Open at the neutral display default (not pinned to the minimum) so the
    // user scrolls only a short distance. This is just a starting position — it
    // is not committed until the user deliberately confirms.
    // Height: 100-250cm, Weight: 30-300kg.
    final int heightIndex = (_currentHeight - 100).clamp(0, 150).toInt();
    final int weightIndex = (_currentWeight - 30).clamp(0, 270).toInt();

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
    // Only allow confirming once the user has deliberately set both values.
    final bool canConfirm = _heightTouched && _weightTouched;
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
                    top: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.lg),
                    left: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.lg),
                    right: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.lg),
                  ),
                  child: Text(
                    'Select height & weight',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: (Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.fontSize ??
                                  20) *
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
                            setState(() {
                              _currentHeight = 100.0 + index;
                              _heightTouched = true;
                            });
                          },
                          children: List.generate(
                            151, // 100-250cm
                            (index) {
                              return Center(
                                child: Text(
                                  '${100 + index} cm',
                                  style:
                                      TextStyle(color: colorScheme.onSurface),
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
                            setState(() {
                              _currentWeight = 30.0 + index;
                              _weightTouched = true;
                            });
                          },
                          children: List.generate(
                            271, // 30-300kg
                            (index) {
                              return Center(
                                child: Text(
                                  '${30 + index} kg',
                                  style:
                                      TextStyle(color: colorScheme.onSurface),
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
                    horizontal: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.lg),
                    vertical: ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.sm),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: canConfirm
                          ? () {
                              // Commit the deliberately-chosen values only now.
                              widget.onHeightChanged(_currentHeight);
                              widget.onWeightChanged(_currentWeight);
                              Navigator.pop(context);
                            }
                          : null,
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        canConfirm ? 'continue' : 'scroll to set',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              color: canConfirm
                                  ? colorScheme.onSurface
                                  : colorScheme.onSurface
                                      .withValues(alpha: 0.4),
                              fontWeight: FontWeight.bold,
                              fontSize: (Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.fontSize ??
                                      15) *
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
}
