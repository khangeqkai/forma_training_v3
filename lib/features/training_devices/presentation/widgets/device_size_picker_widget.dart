import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/responsive_helpers.dart';

class DeviceSizePickerWidget extends StatelessWidget {
  final double selectedSize;
  final Function(double) onSizeChanged;

  const DeviceSizePickerWidget({
    super.key,
    required this.selectedSize,
    required this.onSizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () => _showSizePicker(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppBorderRadius.extraLarge),
        ),
        child: Text(
          '${selectedSize.toInt()}mm',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary,
                fontSize: 16,
              ),
        ),
      ),
    );
  }

  void _showSizePicker(BuildContext context) {
    // Default size range 1-150mm
    const maxSize = 150;
    const minSize = 1;
    final currentIndex = (selectedSize - minSize).clamp(0, maxSize - minSize).toInt();

    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        final mediaQuery = MediaQuery.of(context);
        final screenHeight = mediaQuery.size.height;
        final bottomPadding = mediaQuery.padding.bottom;
        final topPadding = mediaQuery.padding.top;

        // Calculate modal height dynamically
        final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
        final modalHeight = (350 + bottomPadding).clamp(300.0, maxModalHeight);

        return Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppBorderRadius.button),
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
                  borderRadius: BorderRadius.circular(AppBorderRadius.button),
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
                        'Select size',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                                  ResponsiveUtils.responsiveFontScale(context),
                            ),
                      ),
                    ),
                    // Size Picker
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: currentIndex,
                        ),
                        itemExtent: 44,
                        onSelectedItemChanged: (index) {
                          final size = (minSize + index).toDouble();
                          onSizeChanged(size);
                        },
                        children: List.generate(
                          maxSize - minSize + 1,
                          (index) {
                            final size = minSize + index;
                            return Center(
                              child: Text(
                                '${size}mm',
                                style: TextStyle(color: colorScheme.onSurface),
                              ),
                            );
                          },
                        ),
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
                              borderRadius: BorderRadius.circular(AppBorderRadius.card),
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
        );
      },
    );
  }
}