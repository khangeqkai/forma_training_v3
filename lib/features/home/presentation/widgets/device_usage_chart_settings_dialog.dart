import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../domain/entities/device_usage_chart_data_entity.dart';
import '../controllers/device_usage_chart_controller.dart';

class DeviceUsageChartSettingsDialog extends ConsumerStatefulWidget {
  const DeviceUsageChartSettingsDialog({super.key});

  @override
  ConsumerState<DeviceUsageChartSettingsDialog> createState() =>
      _DeviceUsageChartSettingsDialogState();
}

class _DeviceUsageChartSettingsDialogState
    extends ConsumerState<DeviceUsageChartSettingsDialog> {
  late DeviceUsageDateRange _selectedDateRange;

  @override
  void initState() {
    super.initState();
    final state = ref.read(deviceUsageChartControllerProvider);
    _selectedDateRange = state.selectedDateRange;
  }

  void _applySettings() {
    ref
        .read(deviceUsageChartControllerProvider.notifier)
        .applySettingsAndReload(_selectedDateRange);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: 450,
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colorScheme.primaryContainer.withValues(alpha: 0.9),
                    colorScheme.secondary.withValues(alpha: 0.9),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                border: GradientBoxBorder(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.5),
                      colorScheme.secondaryContainer.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  width: 2,
                ),
              ),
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
                                colorScheme.primary.withValues(alpha: 0.2),
                                colorScheme.secondaryContainer
                                    .withValues(alpha: 0.2),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(
                            Icons.settings,
                            color: colorScheme.primary,
                            size:
                                ResponsiveUtils.responsiveIconSize(context, 32),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.lg),
                    ),

                    // Title
                    Text(
                      'Chart Settings',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                            fontSize: (Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.fontSize ??
                                    20) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.lg),
                    ),

                    // Date Range Section
                    Text(
                      'Date Range',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: (Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.fontSize ??
                                    16) *
                                ResponsiveUtils.responsiveFontScale(context),
                          ),
                    ),

                    SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm),
                    ),

                    // Date range options
                    ...DeviceUsageDateRange.values.map((dateRange) {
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
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.md),
                              vertical: ResponsiveUtils.responsiveSpacing(
                                  context, AppSpacing.sm),
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colorScheme.primary.withValues(alpha: 0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.outline.withValues(alpha: 0.3),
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
                                          .withValues(alpha: 0.6),
                                  size: ResponsiveUtils.responsiveIconSize(
                                      context, 20),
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
                                            : FontWeight.normal,
                                        fontSize: (Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.fontSize ??
                                                14) *
                                            ResponsiveUtils.responsiveFontScale(
                                                context),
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
                            child: const Text('Cancel'),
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
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
