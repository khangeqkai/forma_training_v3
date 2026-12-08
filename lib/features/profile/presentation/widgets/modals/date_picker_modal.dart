import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../../../core/theme/responsive_helpers.dart';
import '../../../../../core/theme/spacing.dart';
import '../../../../../core/widgets/glass_panel.dart';

class DatePickerModal extends StatefulWidget {
  final DateTime? initialDate;
  final Function(DateTime) onDateChanged;

  const DatePickerModal({
    super.key,
    this.initialDate,
    required this.onDateChanged,
  });

  @override
  State<DatePickerModal> createState() => _DatePickerModalState();
}

class _DatePickerModalState extends State<DatePickerModal> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();

    // Set default date if none provided (25 years old)
    _selectedDate = widget.initialDate ??
        DateTime.now().subtract(const Duration(days: 365 * 25));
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
              height: ResponsiveUtils.responsiveSpacing(context, 60),
              padding: EdgeInsets.only(
                top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
              ),
              child: Text(
                'Select your birthdate',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: (Theme.of(context).textTheme.titleLarge?.fontSize ?? 20) *
                          ResponsiveUtils.responsiveFontScale(context),
                    ),
              ),
            ),
            // Date picker
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: _selectedDate,
                maximumDate:
                    DateTime.now().subtract(const Duration(days: 365 * 13)),
                minimumDate: DateTime.now()
                    .subtract(const Duration(days: 365 * 120)),
                onDateTimeChanged: (date) {
                  setState(() {
                    _selectedDate = date;
                  });
                  widget.onDateChanged(date);
                },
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
    );
  }

  /// Shows the date picker modal
}
