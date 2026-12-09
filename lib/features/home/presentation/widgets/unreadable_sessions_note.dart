import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/constants/training_strings.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../providers/training_insight_providers.dart';

/// Says how many recent sessions the Home training cards left out because
/// their data can't be read. Shows nothing when every session was read.
class UnreadableSessionsNote extends ConsumerWidget {
  const UnreadableSessionsNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadableRecentSessionsProvider).valueOrNull ?? 0;
    if (count == 0) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(
          top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
      child: Text(TrendInsightStrings.unreadableSessions(count),
          style: InsightText.label(context)),
    );
  }
}
