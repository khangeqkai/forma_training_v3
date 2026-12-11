import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/services/unit_conversion_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../profile/presentation/controllers/profile_controller.dart';
import '../../domain/services/max_pull_new_best.dart';
import '../providers/max_pull_data_provider.dart';
import '../train_strings.dart';

/// The save page's two hand boxes: each hand's max from this session (left
/// box = left hand). Once an edge is picked, a hand that beats its record on
/// that edge is tagged "New best".
class MaxPullHandMaxes extends ConsumerWidget {
  const MaxPullHandMaxes({
    super.key,
    required this.leftKg,
    required this.rightKg,
    required this.deviceId,
  });

  final double leftKg;
  final double rightKg;

  /// The edge picked on the save page; null until one is.
  final String? deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMetric = ref.watch(profileControllerProvider).isMetricUnits;
    final records = _records(ref);

    List<Widget> hand(double kg, double? recordKg) {
      final shown = isMetric ? kg : UnitConversionService.kgToLbs(kg);
      return [
        if (isMaxPullNewBest(sessionKg: kg, recordKg: recordKg)) ...[
          const _NewBestTag(),
          const SizedBox(height: AppSpacing.sm),
        ],
        InsightValue(
          value: kg > 0 ? shown.toStringAsFixed(1) : TrainStrings.noPullYet,
          unit: kg > 0
              ? (isMetric ? TrainStrings.unitKg : TrainStrings.unitLbs)
              : null,
        ),
        Text(TrainStrings.saveHandMaxCaption,
            style: InsightText.label(context)),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InsightHandBoxes(
          left: hand(leftKg, records.left),
          right: hand(rightKg, records.right),
        ),
        if (records.failed) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(TrainStrings.recordCheckFailed,
              style: InsightText.label(context)),
        ],
      ],
    );
  }

  /// Each hand's record on the picked edge. No edge, still loading, or no
  /// max pull on the edge yet: no records, so no tag. Any other failure is
  /// said under the boxes rather than passed off as "not a new best".
  ({double? left, double? right, bool failed}) _records(WidgetRef ref) {
    final id = deviceId;
    if (id == null) return (left: null, right: null, failed: false);
    return ref.watch(maxPullStatisticsByDeviceProvider(id)).when(
          data: (stats) => (
            left: stats.leftHandMax,
            right: stats.rightHandMax,
            failed: false,
          ),
          loading: () => (left: null, right: null, failed: false),
          error: (error, _) => (
            left: null,
            right: null,
            failed: !(error is Failure && error.code == noMaxPullDataCode),
          ),
        );
  }
}

class _NewBestTag extends StatelessWidget {
  const _NewBestTag();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: AppBorderRadii.full,
      ),
      child: Text(
        TrainStrings.newBest,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: AppFontWeight.emphasis,
            ),
      ),
    );
  }
}
