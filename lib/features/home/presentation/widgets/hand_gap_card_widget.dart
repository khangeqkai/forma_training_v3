import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/spacing.dart';
import '../../../../core/constants/training_strings.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../train/presentation/providers/max_pull_test_providers.dart';
import '../../domain/services/hand_gap_service.dart';
import '../controllers/max_pull_chart_controller.dart';

/// Home card: how far apart the two hands are in recent max pull tests, on
/// the edge picked in the Max Pull chart.
class HandGapCardWidget extends ConsumerWidget {
  const HandGapCardWidget({super.key});

  static const _service = HandGapService();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chart = ref.watch(maxPullChartControllerProvider);
    final deviceId = chart.selectedDeviceId;
    final deviceName = chart.availableDevices
        .where((d) => d.id == deviceId)
        .firstOrNull
        ?.nickname;
    final title = deviceName == null
        ? MaxPullInsightStrings.handGapTitle
        : '${MaxPullInsightStrings.handGapTitle} · $deviceName';

    if (deviceId == null) {
      return InsightCard(
        title: title,
        child: Text(MaxPullInsightStrings.handGapNoDevice,
            style: InsightText.body(context)),
      );
    }

    final tests = ref.watch(watchMaxPullTestsByDeviceProvider(deviceId));
    return InsightCard(
      title: title,
      child: ContentSwap(
        child: tests.when(
          loading: () => const InsightPlaceholder.hero(key: ValueKey('loading')),
          error: (error, _) => Text(MaxPullInsightStrings.handGapLoadFailed,
              key: const ValueKey('error'), style: InsightText.body(context)),
          data: (tests) {
            final summary = _service.summarize(tests);
            if (summary == null) {
              return Text(MaxPullInsightStrings.handGapNeedsTests,
                  key: const ValueKey('empty'),
                  style: InsightText.body(context));
            }
            return KeyedSubtree(
                key: const ValueKey('content'),
                child: _content(context, summary));
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, HandGapSummary summary) {
    final current = summary.current;
    final weaker = switch (current.weaker) {
      WeakerHand.left => MaxPullInsightStrings.handGapLeftWeaker,
      WeakerHand.right => MaxPullInsightStrings.handGapRightWeaker,
      WeakerHand.none => MaxPullInsightStrings.handGapEven,
    };
    final largest = summary.largestRecent;
    final detail = largest == null
        ? weaker
        : '$weaker · ${MaxPullInsightStrings.handGapLargest(
            _pct(largest.gapPct),
            DateFormat('d MMM').format(largest.testedAt),
          )}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InsightValue(value: _pct(current.gapPct), hero: true),
              Text(detail, style: InsightText.label(context)),
            ],
          ),
        ),
        const SizedBox(
            width: AppSpacing.md),
        InsightMiniBars(
          values: summary.recent.map((e) => e.gapPct).toList(),
          semanticsLabel: '${MaxPullInsightStrings.handGapBarsLabel}: '
              '${summary.recent.map((e) => _pct(e.gapPct)).join(', ')}',
        ),
      ],
    );
  }

  String _pct(double value) => '${value.toStringAsFixed(0)}%';
}
