import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/constants/training_strings.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';

/// The notes written on one chart day's max pull tests.
class MaxPullNotesDialog extends StatelessWidget {
  const MaxPullNotesDialog({super.key, required this.notes});

  final List<MaxPullNoteEntity> notes;

  @override
  Widget build(BuildContext context) {
    final gap = ResponsiveUtils.responsiveSpacing(context, AppSpacing.md);
    return GlassDialog(
      maxHeight: MediaQuery.of(context).size.height * 0.7,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(
            ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(MaxPullInsightStrings.notesTitle,
                style: InsightText.title(context)),
            for (final note in notes) ...[
              SizedBox(height: gap),
              Text(DateFormat('d MMM, HH:mm').format(note.takenAt),
                  style: InsightText.accent(context)),
              Text(note.text, style: InsightText.body(context)),
            ],
            SizedBox(height: gap),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(MaxPullInsightStrings.notesClose,
                    style: InsightText.body(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
