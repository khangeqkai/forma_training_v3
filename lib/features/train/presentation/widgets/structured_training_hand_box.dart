import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../train_strings.dart';
import 'hand_box.dart';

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

/// One hand box of the structured training session: the hand's rep and set
/// in a [HandBoxFrame].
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
    final onBox = Theme.of(context).colorScheme.onSurface;
    final contentOpacity = isActive ? 1.0 : AppOpacity.handInactiveContent;

    return Semantics(
      container: true,
      label: p == null
          ? '$handName, no repetitions'
          : '$handName, rep ${p.rep} of ${p.totalReps}, '
              'set ${p.set} of ${p.totalSets}',
      excludeSemantics: true,
      child: HandBoxFrame(
        isActive: isActive,
        width: width,
        height: height,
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
                  // Centred, clear of the pips; a short box (short screen)
                  // scales the number down
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm, vertical: AppSpacing.lg),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Opacity(
                          opacity: contentOpacity,
                          child: _RepReadout(progress: p, color: onBox),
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

class _RepReadout extends StatelessWidget {
  final HandBoxProgress progress;
  final Color color;

  const _RepReadout({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${progress.rep}',
          style: textTheme.displayLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            letterSpacing: -2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          TrainStrings.ofTotal(progress.totalReps),
          style: textTheme.titleMedium?.copyWith(
            color: color,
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
            TrainStrings.setProgress(progress.set, progress.totalSets),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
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
