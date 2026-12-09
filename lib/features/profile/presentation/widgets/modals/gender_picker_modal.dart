import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../../../../../core/widgets/glass_panel.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../profile_strings.dart';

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
      child: GlassPanel(
        style: GlassPanelStyle.sheet,
        height: modalHeight,
        child: Column(
          children: [
            // Header with title
            Container(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxxl),
              padding: EdgeInsets.only(
                top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
              ),
              child: Text(
                AppStrings.selectGender,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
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
                      child: Text(AppStrings.male,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface))),
                  Center(
                      child: Text(AppStrings.female,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface))),
                  Center(
                      child: Text(AppStrings.other,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface))),
                ],
              ),
            ),
            // Continue button
            Container(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxxl),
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
                    ProfileStrings.continueButton,
                    style:
                        Theme.of(context).textTheme.titleMedium?.copyWith(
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
  }

  /// Shows the gender picker modal
}
