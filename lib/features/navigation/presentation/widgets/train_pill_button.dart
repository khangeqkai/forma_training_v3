import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/bottom_bar_geometry.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';

/// The accent-coloured "Train" button in the centre of the bottom bar.
///
/// Keeps its colour when its tab is active and shows a ring with a gap
/// around itself instead.
class TrainPillButton extends StatelessWidget {
  const TrainPillButton({
    super.key,
    required this.isSelected,
    required this.onPressed,
  });

  final bool isSelected;
  final VoidCallback onPressed;

  static const double _ringGap = AppSpacing.xs;
  static const double _ringWidth = 2;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final geometry = BottomBarGeometry.of(context);
    final accent = colorScheme.secondaryContainer;
    final foreground = colorScheme.onSecondaryContainer;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < BottomBarGeometry.trainPillWidth
            ? constraints.maxWidth
            : BottomBarGeometry.trainPillWidth;

        return Center(
          child: Semantics(
            button: true,
            selected: isSelected,
            label: 'Train',
            excludeSemantics: true,
            onTap: onPressed,
            child: SizedBox(
              width: width,
              height: geometry.buttonSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -(_ringGap + _ringWidth),
                    right: -(_ringGap + _ringWidth),
                    top: -(_ringGap + _ringWidth),
                    bottom: -(_ringGap + _ringWidth),
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 200),
                        opacity: isSelected ? 1 : 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppBorderRadius.button + _ringGap,
                            ),
                            border:
                                Border.all(color: accent, width: _ringWidth),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: accent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppBorderRadius.button),
                        ),
                        shadows: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(
                              0,
                              BottomBarGeometry.buttonShadowOffsetY,
                            ),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppBorderRadius.button),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onPressed();
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.fitness_center,
                                size: ResponsiveUtils.responsiveIconSize(
                                    context, 24),
                                color: foreground,
                              ),
                              SizedBox(
                                width: ResponsiveUtils.responsiveSpacing(
                                    context, AppSpacing.sm),
                              ),
                              Text(
                                'Train',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: foreground,
                                      fontWeight: FontWeight.w700,
                                      fontSize: GridTypography.size16 *
                                          ResponsiveUtils
                                              .responsiveFontScale(context),
                                      height: GridTypography.height16,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
