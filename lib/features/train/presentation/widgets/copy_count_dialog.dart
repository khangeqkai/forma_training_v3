import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';

class CopyCountDialog extends StatefulWidget {
  const CopyCountDialog({super.key});

  @override
  State<CopyCountDialog> createState() => _CopyCountDialogState();
}

class _CopyCountDialogState extends State<CopyCountDialog> {
  late FixedExtentScrollController _countController;
  int _currentCount = 1;

  @override
  void initState() {
    super.initState();
    _countController = FixedExtentScrollController(initialItem: 0);
  }

  @override
  void dispose() {
    _countController.dispose();
    super.dispose();
  }

  void _handleSave() {
    Navigator.of(context).pop(_currentCount);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final bottomPadding = mediaQuery.padding.bottom;
    final topPadding = mediaQuery.padding.top;

    // Calculate modal height dynamically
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
                      'How many copies?',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                    ),
                  ),
                  // Picker
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _countController,
                      itemExtent: 44,
                      onSelectedItemChanged: (index) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _currentCount = index + 1;
                        });
                      },
                      children: List.generate(
                        20, // 1-20 copies
                        (index) {
                          return Center(
                            child: Text(
                              '${index + 1}',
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
}
