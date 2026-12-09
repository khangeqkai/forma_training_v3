import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../controllers/max_pull_chart_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_strings.dart';
import '../home_strings.dart';

class MaxPullChartSettingsDialog extends ConsumerStatefulWidget {
  const MaxPullChartSettingsDialog({super.key});

  @override
  ConsumerState<MaxPullChartSettingsDialog> createState() =>
      _MaxPullChartSettingsDialogState();
}

class _MaxPullChartSettingsDialogState
    extends ConsumerState<MaxPullChartSettingsDialog> {
  late MaxPullDateRange _selectedDateRange;

  @override
  void initState() {
    super.initState();
    final state = ref.read(maxPullChartControllerProvider);
    _selectedDateRange = state.selectedDateRange;
  }

  void _applySettings() {
    ref.read(maxPullChartControllerProvider.notifier).applySettingsAndReload(
          dateRange: _selectedDateRange,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GlassDialog(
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
                Container(
                  padding: EdgeInsets.all(
                    ResponsiveUtils.responsiveSpacing(
                        context, AppSpacing.md),
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primary.withValues(alpha: AppOpacity.x20),
                        AppColors.accent
                            .withValues(alpha: AppOpacity.x20),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                  ),
                  child: Icon(
                    Icons.settings,
                    color: colorScheme.primary,
                    size:
                        ResponsiveUtils.responsiveIconSize(context, AppIconSizes.lg),
                  ),
                ),
              ],
            ),

            SizedBox(
              height: ResponsiveUtils.responsiveSpacing(
                  context, AppSpacing.lg),
            ),

            // Title
            Center(
              child: Text(
                HomeStrings.chartSettings,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),

            SizedBox(
              height: ResponsiveUtils.responsiveSpacing(
                  context, AppSpacing.lg),
            ),

            // Date Range Section
            Text(
              HomeStrings.dateRange,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
            ),

            SizedBox(
              height: ResponsiveUtils.responsiveSpacing(
                  context, AppSpacing.sm),
            ),

            // Date range options
            ...MaxPullDateRange.values.map((dateRange) {
              final isSelected = _selectedDateRange == dateRange;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.xs),
                ),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedDateRange = dateRange;
                    });
                  },
                  borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.md),
                      vertical: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm),
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary.withValues(alpha: AppOpacity.x20)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                      border: Border.all(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.outline.withValues(alpha: AppOpacity.x30),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.onSurface
                                  .withValues(alpha: AppOpacity.x60),
                          size: ResponsiveUtils.responsiveIconSize(
                              context, AppIconSizes.md),
                        ),
                        SizedBox(
                          width: ResponsiveUtils.responsiveSpacing(
                              context, AppSpacing.sm),
                        ),
                        Text(
                          dateRange.label,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            SizedBox(
              height: ResponsiveUtils.responsiveSpacing(
                  context, AppSpacing.lg),
            ),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md),
                      ),
                    ),
                    child: const Text(AppStrings.cancel),
                  ),
                ),
                SizedBox(
                  width: ResponsiveUtils.responsiveSpacing(
                      context, AppSpacing.md),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: _applySettings,
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: ResponsiveUtils.responsiveSpacing(
                            context, AppSpacing.md),
                      ),
                    ),
                    child: const Text(HomeStrings.apply),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
