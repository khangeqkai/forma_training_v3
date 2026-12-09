import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';
import '../training_devices_strings.dart';

class DeviceSizePickerWidget extends StatelessWidget {
  final double selectedSize;
  final Function(double) onSizeChanged;

  // Sheet layout measurements (on the 8-point grid).
  static const double _modalBaseHeight = 352;
  static const double _modalMinHeight = 296;
  static const double _barHeight = 64;

  const DeviceSizePickerWidget({
    super.key,
    required this.selectedSize,
    required this.onSizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return FormFieldSurface(
      onTap: () => _showSizePicker(context),
      child: Text(
        '${selectedSize.toInt()}mm',
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colorScheme.primary,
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
        final maxModalHeight = screenHeight - topPadding - bottomPadding - AppSpacing.xl;
        final modalHeight = (_modalBaseHeight + bottomPadding).clamp(_modalMinHeight, maxModalHeight);

        return Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: GlassPanel(
            style: GlassPanelStyle.sheet,
            height: modalHeight,
            child: Column(
                  children: [
                    // Header with title
                    Container(
                      height: ResponsiveUtils.responsiveSpacing(context, _barHeight),
                      padding: EdgeInsets.only(
                        top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                      ),
                      child: Text(
                        TrainingDevicesStrings.selectSize,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    // Size Picker
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: currentIndex,
                        ),
                        itemExtent: AppComponentHeights.buttonMedium,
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
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    // Continue button
                    Container(
                      height: ResponsiveUtils.responsiveSpacing(context, _barHeight),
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
                              borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                            ),
                          ),
                          child: Text(
                            TrainingDevicesStrings.continueLabel,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
          ),
        );
      },
    );
  }
}