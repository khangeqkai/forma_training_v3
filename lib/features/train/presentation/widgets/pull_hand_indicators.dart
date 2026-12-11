import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/snackbar_service.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../device/domain/services/training_pull_check.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../train_strings.dart';
import '../utils/training_screen_layout.dart';
import 'hand_box.dart';
import '../../../../core/widgets/tap_target.dart';

/// Max pull and Playground: a box per hand with that hand's best pull this
/// session, the hand being pulled in gold with the arrow under it. Tap a box
/// to pull with that hand. Shown from the start, so the hand can be seen and
/// picked before the first pull; a hand that has not pulled shows a dash.
class PullHandIndicators extends ConsumerWidget {
  const PullHandIndicators({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = TrainingScreenLayout.of(context);
    final training = ref.watch(trainingModeControllerProvider);
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;
    final session = training.currentSession;
    final hand = training.selectedHand;

    void select(HandSelection tapped) {
      if (tapped == hand) return;
      final pulling = isPulling(
        training,
        linkHasProblem: ref.read(trainingLinkControllerProvider).hasProblem,
      );
      if (pulling) {
        SnackBarService.showWarning(context, TrainStrings.letGoToSwitchHand);
        return;
      }
      ref.read(trainingModeControllerProvider.notifier).selectHand(tapped);
    }

    Widget box(
            HandSelection boxHand, String name, double? best, double width) =>
        _PullHandBox(
          handName: name,
          bestKg: best,
          isMetric: isMetric,
          isActive: hand == boxHand,
          width: width,
          height: layout.handBoxHeight,
          onTap: () => select(boxHand),
        );

    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned(
            top: layout.handBoxTop,
            left: 0,
            right: 0,
            child: LayoutBuilder(builder: (context, constraints) {
              final width = (constraints.maxWidth - AppSpacing.sm) / 2;
              return Row(
                children: [
                  box(HandSelection.left, TrainStrings.leftHandFull,
                      session?.leftMaxValue, width),
                  AppSizedBox.widthSm,
                  box(HandSelection.right, TrainStrings.rightHandFull,
                      session?.rightMaxValue, width),
                ],
              );
            }),
          ),
          Positioned(
            top: layout.arrowTop,
            left: 0,
            right: 0,
            child: HandArrowRow(
              left: hand == HandSelection.left,
              right: hand == HandSelection.right,
              size: layout.arrowSize,
            ),
          ),
        ],
      ),
    );
  }
}

class _PullHandBox extends StatelessWidget {
  final String handName;

  /// The hand's best pull this session in kg; null or 0 before it pulls.
  final double? bestKg;
  final bool isMetric;
  final bool isActive;
  final double width;
  final double height;
  final VoidCallback onTap;

  const _PullHandBox({
    required this.handName,
    required this.bestKg,
    required this.isMetric,
    required this.isActive,
    required this.width,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final best = bestKg;
    final hasPulled = best != null && best > 0;
    final unit = isMetric ? TrainStrings.unitKg : TrainStrings.unitLbs;
    final value = hasPulled
        ? (isMetric ? best : UnitConversionService.kgToLbs(best))
            .toStringAsFixed(1)
        : null;
    final textTheme = Theme.of(context).textTheme;
    final color = Theme.of(context).colorScheme.onSurface;

    return Semantics(
      button: true,
      selected: isActive,
      label: value == null
          ? TrainStrings.handNoPullYet(handName)
          : TrainStrings.handBest(handName, value, unit),
      excludeSemantics: true,
      child: TapTarget(
        onTap: onTap,
        child: HandBoxFrame(
          isActive: isActive,
          width: width,
          height: height,
          // Centred; a short box (short screen) scales the number down
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm, vertical: AppSpacing.lg),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Opacity(
                  opacity: isActive ? 1.0 : AppOpacity.handInactiveContent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        value ?? TrainStrings.noPullYet,
                        style: textTheme.displayLarge?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -2,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        TrainStrings.handBestCaption(unit),
                        style: textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
