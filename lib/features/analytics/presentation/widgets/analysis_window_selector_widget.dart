import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../controllers/analysis_window_controller.dart';
import '../../../../core/theme/typography.dart';

/// Widget for selecting the analysis window duration using a dropdown
class AnalysisWindowSelectorWidget extends ConsumerWidget {
  const AnalysisWindowSelectorWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(analysisWindowControllerProvider.notifier);
    final selectedWindow = ref.watch(analysisWindowControllerProvider);
    final availableWindows = controller.availableWindows;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
        vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Analysis Window',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                      fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                      height: GridTypography.height14,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<double>(
                      value: selectedWindow,
                      isExpanded: true,
                      dropdownColor: Theme.of(context).colorScheme.surface,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                            height: GridTypography.height14,
                            fontWeight: FontWeight.w600,
                          ),
                      items: availableWindows.map((window) {
                        final label = _formatWindowLabel(window);
                        final description = _getWindowDescription(window);

                        return DropdownMenuItem<double>(
                          value: window,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                label,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontSize: GridTypography.size14 * ResponsiveUtils.responsiveFontScale(context),
                                      height: GridTypography.height14,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              if (description != null)
                                Text(
                                  description,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                                        fontSize: GridTypography.size11 * ResponsiveUtils.responsiveFontScale(context),
                                        height: GridTypography.height11,
                                      ),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.setWindow(value);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 4)),
          Text(
            'Time window for calculating "Sustainable Force" metric. Longer windows measure endurance capacity, shorter windows measure explosive power sustainability.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                  fontSize: GridTypography.size10 * ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height10,
                  fontStyle: FontStyle.italic,
                ),
          ),
        ],
      ),
    );
  }

  String _formatWindowLabel(double windowMs) {
    if (windowMs == AnalysisWindowController.autoWindow) {
      return 'Auto';
    }
    final seconds = windowMs / 1000.0;
    return '${seconds.toStringAsFixed(1)}s';
  }

  String? _getWindowDescription(double windowMs) {
    if (windowMs == AnalysisWindowController.autoWindow) {
      return 'Adaptive';
    }
    return null;
  }
}
