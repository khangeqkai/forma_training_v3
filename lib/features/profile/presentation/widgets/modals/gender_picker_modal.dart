import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/theme/spacing.dart';

class GenderPickerModal extends StatefulWidget {
  final Gender? initialGender;
  final Function(Gender) onGenderChanged;

  const GenderPickerModal({
    super.key,
    this.initialGender,
    required this.onGenderChanged,
  });

  @override
  State<GenderPickerModal> createState() => _GenderPickerModalState();
}

class _GenderPickerModalState extends State<GenderPickerModal> {
  late FixedExtentScrollController _scrollController;
  late Gender _selectedGender;

  @override
  void initState() {
    super.initState();

    // Set default gender if none provided
    _selectedGender = widget.initialGender ?? const Gender.male();

    // Set scroll controller to correct initial position
    final genders = [
      const Gender.male(),
      const Gender.female(),
      const Gender.other(),
    ];

    int initialIndex = 0;
    for (int i = 0; i < genders.length; i++) {
      if (genders[i].runtimeType == _selectedGender.runtimeType) {
        initialIndex = i;
        break;
      }
    }

    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
    final modalHeight = (373 + bottomPadding).clamp(300.0, maxModalHeight);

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
                    'Select your gender',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                              ResponsiveUtils.responsiveFontScale(context),
                        ),
                  ),
                ),
                // Gender picker
                Expanded(
                  child: CupertinoPicker(
                    scrollController: _scrollController,
                    itemExtent: 44,
                    onSelectedItemChanged: (index) {
                      final genders = [
                        const Gender.male(),
                        const Gender.female(),
                        const Gender.other(),
                      ];
                      setState(() {
                        _selectedGender = genders[index];
                      });
                      widget.onGenderChanged(genders[index]);
                    },
                    children: [
                      Center(
                          child: Text('Male',
                              style: TextStyle(color: colorScheme.onSurface))),
                      Center(
                          child: Text('Female',
                              style: TextStyle(color: colorScheme.onSurface))),
                      Center(
                          child: Text('Other',
                              style: TextStyle(color: colorScheme.onSurface))),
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

  /// Shows the gender picker modal
}
