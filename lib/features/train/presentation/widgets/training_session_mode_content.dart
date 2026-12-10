import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../training_session_strings.dart';
import 'centralized_real_time_force_chart.dart';
import 'max_pull_hand_indicators_widget.dart';
import 'max_pull_value_display_widget.dart';
import 'training_start_error_view.dart';
import 'training_title_overlay_widget.dart';

/// What a playground or max pull session shows over its background: the
/// loading state, the start error, or the live chart for the mode.
class TrainingSessionModeContent extends StatelessWidget {
  final String trainingType;
  final bool isInitializing;
  final bool startFailed;

  /// The reason for [startFailed] when known (e.g. several devices
  /// connected); otherwise the general start error is shown.
  final String? startError;
  final bool hasReachedThreshold;

  /// Space under the chart, measured by the page above its safe area.
  final double chartBottomPadding;
  final VoidCallback onTare;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const TrainingSessionModeContent({
    super.key,
    required this.trainingType,
    required this.isInitializing,
    required this.startFailed,
    this.startError,
    required this.hasReachedThreshold,
    required this.chartBottomPadding,
    required this.onTare,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    if (isInitializing) return _buildInitializingContent(context);
    if (startFailed) {
      return TrainingStartErrorView(
        message: startError ?? TrainingSessionStrings.startErrorMessage,
        onRetry: onRetry,
        onBack: onBack,
      );
    }
    return switch (trainingType) {
      'playground' => _buildPlaygroundContent(),
      'max_pull' => _buildMaxPullContent(),
      _ => throw StateError(
          'TrainingSessionPage has no layout for "$trainingType"; '
          'it supports playground and max_pull only.',
        ),
    };
  }

  Widget _buildPlaygroundContent() {
    return Stack(
      children: [
        // Chart takes full available space
        Padding(
          padding: EdgeInsets.only(bottom: chartBottomPadding),
          child: CentralizedRealTimeForceChart(
            onTap: onTare,
          ),
        ),
        // Title overlay
        const TrainingTitleOverlayWidget(
          title: AppStrings.playground,
          icon: Icons.accessibility_new,
        ),
      ],
    );
  }

  Widget _buildMaxPullContent() {
    return Stack(
      children: [
        // Chart takes full available space (same as playground mode)
        Padding(
          padding: EdgeInsets.only(bottom: chartBottomPadding),
          child: CentralizedRealTimeForceChart(
            onTap: onTare,
          ),
        ),
        // Title overlay
        const TrainingTitleOverlayWidget(
          title: AppStrings.maxPull,
          icon: Icons.timeline,
        ),
        // Hand indicators (L-R containers and polygons)
        MaxPullHandIndicatorsWidget(hasReachedThreshold: hasReachedThreshold),
        // Max value displays
        MaxPullValueDisplayWidget(hasReachedThreshold: hasReachedThreshold),
      ],
    );
  }

  Widget _buildInitializingContent(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      children: [
        // Chart takes full available space but shows loading state
        Padding(
          padding: EdgeInsets.only(bottom: chartBottomPadding),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: AppOpacity.x10),
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: AppOpacity.x20),
                width: 1.0,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: colorScheme.primary,
                    strokeWidth: 3,
                  ),
                  SizedBox(
                      height: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.md)),
                  Text(
                    TrainingSessionStrings.initializingTraining,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Title overlay
        TrainingTitleOverlayWidget(
          title: trainingType == 'playground'
              ? AppStrings.playground
              : AppStrings.maxPull,
          icon: trainingType == 'playground'
              ? Icons.accessibility_new
              : Icons.timeline,
        ),
      ],
    );
  }
}
