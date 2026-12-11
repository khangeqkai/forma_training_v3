import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../train/domain/entities/max_pull_session_entity.dart';
import '../analytics_strings.dart';
import '../services/session_display_service.dart';
import 'insight_force_format.dart';
import 'session_list_row.dart';

/// A max pull session in the session list.
class SessionCardWidget extends ConsumerWidget {
  final MaxPullSessionEntity session;
  final VoidCallback onTap;

  const SessionCardWidget({
    super.key,
    required this.session,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    final display = SessionDisplayService();
    final bestHandKg = session.maxPullLeft > session.maxPullRight
        ? session.maxPullLeft
        : session.maxPullRight;

    return SessionListRow(
      title: AnalyticsStrings.maxPullTitle,
      detail: AnalyticsStrings.sessionRowDetail(
        date: AnalyticsStrings.rowDate(session.createdAt,
            currentYear: DateTime.now().year),
        device: session.deviceName,
        rating: session.sessionRating.isEmpty
            ? null
            : display.getSessionRatingDisplayName(session.sessionRating),
      ),
      leadValue: force.value(bestHandKg),
      leadUnit: force.unit,
      leadLabel: AnalyticsStrings.bestHand,
      onTap: onTap,
    );
  }
}
