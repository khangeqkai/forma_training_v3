import 'package:flutter/material.dart';
import '../../../../core/theme/opacity.dart';
import '../../../../core/theme/theme_provider.dart';

/// Which rep and set one hand box shows.
class HandBoxProgress {
  final int rep;
  final int totalReps;
  final int set;
  final int totalSets;

  const HandBoxProgress({
    required this.rep,
    required this.totalReps,
    required this.set,
    required this.totalSets,
  });
}

/// One hand box of the structured training session. The box's position says
/// which hand it is (left box = left hand), so it carries no letter.
class StructuredTrainingHandBox extends StatelessWidget {
  /// More sets than this are shown as "Set x/y" text instead of pips.
  static const int maxPips = 12;

  final String handName;
  final HandBoxProgress? progress;
  final bool isActive;
  final double width;
  final double height;

  const StructuredTrainingHandBox({
    super.key,
    required this.handName,
    required this.progress,
    required this.isActive,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final scheme = Theme.of(context).colorScheme;
    final onBox = scheme.onInverseSurface;
    final radius = BorderRadius.circular(AppBorderRadius.card);
    final contentOpacity = isActive ? 1.0 : AppOpacity.handInactiveContent;

    return Semantics(
      container: true,
      label: p == null
          ? '$handName, no repetitions'
          : '$handName, rep ${p.rep} of ${p.totalReps}, '
              'set ${p.set} of ${p.totalSets}',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: AppDurations.medium,
        curve: Curves.easeInOut,
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: isActive
              ? const LinearGradient(
                  // 160 degrees: mostly downward, leaning slightly left.
                  begin: Alignment(-0.34, -0.94),
                  end: Alignment(0.34, 0.94),
                  colors: [AppColors.handActiveStart, AppColors.handActiveEnd],
                )
              : null,
          color: isActive
              ? null
              : onBox.withValues(alpha: AppOpacity.handInactiveFill),
          border: isActive
              ? null
              : Border.all(
                  width: AppBorderWidth.hairline,
                  color:
                      onBox.withValues(alpha: AppOpacity.handInactiveBorder),
                ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.handActiveEnd
                        .withValues(alpha: AppOpacity.handShadow),
                    blurRadius: AppSpacing.lg,
                    offset: const Offset(0, AppSpacing.sm),
                  ),
                ]
              : null,
        ),
        child: p == null
            ? null
            : Stack(
                children: [
                  Positioned(
                    top: AppSpacing.md,
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    child: _SetIndicator(
                      progress: p,
                      isActive: isActive,
                      color: onBox,
                    ),
                  ),
                  Center(
                    child: Opacity(
                      opacity: contentOpacity,
                      child: _RepReadout(progress: p, color: onBox),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _RepReadout extends StatelessWidget {
  final HandBoxProgress progress;
  final Color color;

  const _RepReadout({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scale = ResponsiveUtils.responsiveFontScale(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${progress.rep}',
          style: textTheme.displayLarge?.copyWith(
            color: color,
            fontSize: GridTypography.size64 * scale,
            height: GridTypography.height64,
            fontWeight: FontWeight.w700,
            letterSpacing: -2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          'of ${progress.totalReps}',
          style: textTheme.titleMedium?.copyWith(
            color: color,
            fontSize: GridTypography.size18 * scale,
            height: GridTypography.height18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SetIndicator extends StatelessWidget {
  final HandBoxProgress progress;
  final bool isActive;
  final Color color;

  const _SetIndicator({
    required this.progress,
    required this.isActive,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (progress.totalSets > StructuredTrainingHandBox.maxPips) {
      return Center(
        child: Opacity(
          opacity: isActive ? 1.0 : AppOpacity.handInactiveContent,
          child: Text(
            'Set ${progress.set}/${progress.totalSets}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontSize: GridTypography.size12 *
                      ResponsiveUtils.responsiveFontScale(context),
                  height: GridTypography.height12,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      );
    }

    final lit = color.withValues(
      alpha: isActive ? AppOpacity.pipLitActive : AppOpacity.pipLitInactive,
    );
    final dim = color.withValues(
      alpha: isActive ? AppOpacity.pipDimActive : AppOpacity.pipDimInactive,
    );

    return Row(
      children: [
        for (var i = 0; i < progress.totalSets; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Container(
              height: AppSpacing.xs,
              decoration: BoxDecoration(
                color: i < progress.set ? lit : dim,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
