import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/bottom_bar_geometry.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/first_sync_notice.dart';
import '../../../../core/widgets/insight_placeholder.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../../core/widgets/notice_card.dart';
import '../../../../core/widgets/unified_bottom_bar.dart';
import '../providers/stats_providers.dart';
import '../stats_strings.dart';
import '../widgets/your_numbers_cards.dart';

/// The page while its data loads: the All time card and a second card.
class _PagePlaceholder extends StatelessWidget {
  const _PagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InsightCard(child: InsightPlaceholder.hero()),
        SizedBox(height: AppSpacing.md),
        InsightCard(child: InsightPlaceholder.rows()),
      ],
    );
  }
}

/// The user's all-time stats from data already stored: totals, records,
/// when they pull strongest and how their sessions go. Opened from the
/// Profile row and the Home "All time" card.
class YourNumbersPage extends ConsumerWidget {
  const YourNumbersPage({super.key});

  static Future<void> open(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const YourNumbersPage()),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runs = ref.watch(trainingRunsProvider);
    final tests = ref.watch(statsMaxPullTestsProvider);
    const padding =
        AppSpacing.pageContent;
    const gap = AppSpacing.md;

    final Widget content;
    final error = runs.error ?? tests.error;
    if (error != null) {
      content = FirstSyncGate(
        key: const ValueKey('error'),
        error: error,
        child: InsightCard(
          child: Text(StatsStrings.loadError(error),
              style: InsightText.body(context)),
        ),
      );
    } else if (!runs.hasValue || !tests.hasValue) {
      content = const _PagePlaceholder(key: ValueKey('loading'));
    } else if (runs.value!.runs.isEmpty && tests.value!.tests.isEmpty) {
      content = const FirstSyncGate(
        key: ValueKey('empty'),
        child: NoticeCard(
          icon: Icons.insights_outlined,
          title: StatsStrings.noDataTitle,
          message: StatsStrings.noDataMessage,
        ),
      );
    } else {
      content = YourNumbersCards(
          key: const ValueKey('content'), runs: runs.value!, tests: tests.value!);
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: ListView(
                padding: EdgeInsets.fromLTRB(padding, padding, padding,
                    BottomBarGeometry.of(context).contentClearance),
                children: [
                  Text(
                    StatsStrings.pageTitle,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: gap),
                  ContentSwap(child: content),
                ],
              ),
            ),
            UnifiedBottomBar.backOnly(),
          ],
        ),
      ),
    );
  }
}
