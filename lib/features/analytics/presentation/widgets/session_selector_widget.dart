import 'package:flutter/material.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../train/domain/entities/max_pull_session_entity.dart';

class SessionSelectorWidget extends StatelessWidget {
  final List<MaxPullSessionEntity> sessions;
  final MaxPullSessionEntity? selectedSession;
  final ValueChanged<MaxPullSessionEntity> onSessionSelected;

  const SessionSelectorWidget({
    super.key,
    required this.sessions,
    required this.selectedSession,
    required this.onSessionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.transparent,
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Session',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(
                height:
                    ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  final isSelected = selectedSession?.id == session.id;

                  return Padding(
                    padding: EdgeInsets.only(
                      right: ResponsiveUtils.responsiveSpacing(
                          context, AppSpacing.sm),
                    ),
                    child: FilterChip(
                      selected: isSelected,
                      label: Text(_getSessionLabel(session, index)),
                      onSelected: (selected) {
                        if (selected) {
                          onSessionSelected(session);
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSessionLabel(MaxPullSessionEntity session, int index) {
    final date = session.createdAt;
    return '${date.month}/${date.day} #${index + 1}';
  }
}