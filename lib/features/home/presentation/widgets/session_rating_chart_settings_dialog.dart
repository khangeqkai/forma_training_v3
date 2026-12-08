import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../domain/entities/session_rating_chart_data_entity.dart';
import '../controllers/session_rating_chart_controller.dart';
import '../../../../core/widgets/glass_panel.dart';

class SessionRatingChartSettingsDialog extends ConsumerStatefulWidget {
  const SessionRatingChartSettingsDialog({super.key});

  @override
  ConsumerState<SessionRatingChartSettingsDialog> createState() =>
      _SessionRatingChartSettingsDialogState();
}

class _SessionRatingChartSettingsDialogState
    extends ConsumerState<SessionRatingChartSettingsDialog> {
  late SessionRatingDateRange _selectedDateRange;

  @override
  void initState() {
    super.initState();
    final state = ref.read(sessionRatingChartControllerProvider);
    _selectedDateRange = state.selectedDateRange;
  }

  void _applySettings() {
    ref
        .read(sessionRatingChartControllerProvider.notifier)
        .applySettingsAndReload(_selectedDateRange);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GlassDialog(
      maxHeight: MediaQuery.of(context).size.height * 0.6,
      child: Padding(
        padding: EdgeInsets.all(
          ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Session Rating Settings',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: ResponsiveUtils.responsiveFontScale(context) * 18,
                      ),
                ),
              ],
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

            // Date Range Section
            Text(
              'Date Range',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: ResponsiveUtils.responsiveFontScale(context) * 14,
                  ),
            ),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),

            // Date range options
            ...SessionRatingDateRange.values.map((dateRange) {
              final isSelected = _selectedDateRange == dateRange;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
                ),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedDateRange = dateRange;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                      vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary.withValues(alpha: 0.2)
                          : colorScheme.surface.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.primary.withValues(alpha: 0.2),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                          color: colorScheme.primary,
                          size: ResponsiveUtils.responsiveIconSize(context, 20),
                        ),
                        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                        Text(
                          dateRange.displayName,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                fontSize: ResponsiveUtils.responsiveFontScale(context) * 14,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            SizedBox(height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),

            // Apply button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _applySettings,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(
                    vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Apply',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: ResponsiveUtils.responsiveFontScale(context) * 16,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
