import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';

class DeviceColorPickerWidget extends StatelessWidget {
  final Color selectedColor;
  final Function(Color) onColorChanged;

  const DeviceColorPickerWidget({
    super.key,
    required this.selectedColor,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _showColorPicker(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: selectedColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _getColorName(selectedColor),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.primary,
                      fontSize: 16,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getColorName(Color color) {
    // Convert color to hex string for display (with # for user friendliness)
    final r = ((color.r * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
    final g = ((color.g * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
    final b = ((color.b * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0');
    return '#$r$g$b'.toUpperCase();
  }

  void _showColorPicker(BuildContext context) {
    Color tempColor = selectedColor;

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        final mediaQuery = MediaQuery.of(context);
        final screenHeight = mediaQuery.size.height;
        final bottomPadding = mediaQuery.padding.bottom;
        final topPadding = mediaQuery.padding.top;

        // Calculate modal height dynamically
        final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
        final modalHeight = (500 + bottomPadding).clamp(400.0, maxModalHeight);

        return Dialog(
          backgroundColor: Colors.transparent,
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
                        'Pick a color',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                                  ResponsiveUtils.responsiveFontScale(context),
                            ),
                      ),
                    ),
                    // Color Picker
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
                        child: ColorPicker(
                          pickerColor: selectedColor,
                          onColorChanged: (Color color) {
                            tempColor = color;
                          },
                          pickerAreaHeightPercent: 0.8,
                          enableAlpha: false,
                          displayThumbColor: true,
                          paletteType: PaletteType.hsvWithHue,
                          labelTypes: const [],
                          portraitOnly: true,
                        ),
                      ),
                    ),
                    // Action buttons
                    Container(
                      height: ResponsiveUtils.responsiveSpacing(context, 60),
                      padding: EdgeInsets.symmetric(
                        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              child: Text(
                                'cancel',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                                      fontWeight: FontWeight.w600,
                                      fontSize: (Theme.of(context).textTheme.titleMedium?.fontSize ?? 15) *
                                          ResponsiveUtils.responsiveFontScale(context),
                                    ),
                              ),
                            ),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md)),
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                onColorChanged(tempColor);
                                Navigator.of(context).pop();
                              },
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
                        ],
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