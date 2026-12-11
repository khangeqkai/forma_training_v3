import 'package:flutter/material.dart';

import '../../domain/entities/training_session_analytics_entity.dart';
import '../analytics_strings.dart';
import '../pages/training_session_overview_page.dart';
import '../services/session_display_service.dart';
import 'session_list_row.dart';

/// A structured training session in the session list.
class TrainingSessionListCard extends StatelessWidget {
  const TrainingSessionListCard({super.key, required this.session});

  final TrainingSessionAnalyticsEntity session;

  @override
  Widget build(BuildContext context) {
    final display = SessionDisplayService();
    return SessionListRow(
      title: session.trainingProfileSnapshot.name,
      detail: AnalyticsStrings.sessionRowDetail(
        date: AnalyticsStrings.rowDate(session.completedAt,
            currentYear: DateTime.now().year),
        device: session.deviceSnapshot?.name,
        rating: session.sessionRating.isEmpty
            ? null
            : display.getSessionRatingDisplayName(session.sessionRating),
      ),
      leadValue: '${session.completedRepsCount}/${session.totalRepsCount}',
      leadLabel: AnalyticsStrings.repsLabel,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              TrainingSessionOverviewPage(sessionId: session.id),
        ),
      ),
    );
  }
}
