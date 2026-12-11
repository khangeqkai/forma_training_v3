import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/data_rows.dart';
import '../../../../core/widgets/list_group.dart';
import '../../../analytics/domain/services/rep_hand_resolver.dart';
import '../../../analytics/presentation/widgets/insight_force_format.dart';
import '../../domain/entities/stats_entities.dart';
import '../stats_strings.dart';
import '../utils/stats_format.dart';

/// The user's all-time bests, one row each. Rows without a record yet are
/// left out; the caller hides the group when every row is.
class RecordsGroup extends ConsumerWidget {
  const RecordsGroup({super.key, required this.records});

  final RecordsEntity records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final force = InsightForceFormat.watch(ref);
    final now = DateTime.now();
    final highest = records.highestForce;
    final onTarget = records.longestOnTarget;
    final repeated = records.mostRepeated;
    final clean = records.cleanSessions;
    return ListGroup(
      label: StatsStrings.recordsTitle,
      children: [
        if (highest != null)
          _row(
            title: StatsStrings.highestForce,
            subtitle: [
              highest.hand == TrainingHand.left
                  ? StatsStrings.leftHand
                  : StatsStrings.rightHand,
              if (highest.deviceName != null) highest.deviceName!,
              StatsFormat.date(highest.at, now),
            ].join(' · '),
            value: force.value(highest.kg),
            unit: force.unit,
          ),
        if (onTarget != null)
          _row(
            title: StatsStrings.longestOnTarget,
            subtitle:
                '${onTarget.workoutName} · ${StatsFormat.date(onTarget.at, now)}',
            value: onTarget.seconds.toStringAsFixed(1),
            unit: 's',
          ),
        if (repeated != null)
          _row(
            title: StatsStrings.mostRepeated,
            subtitle: StatsStrings.repeatedDetail(
                repeated.name, StatsFormat.date(repeated.firstRunAt, now)),
            value: '${repeated.runs}×',
          ),
        if (clean != null)
          _row(
            title: StatsStrings.cleanSessions,
            subtitle: StatsStrings.cleanDetail(clean.bestRun),
            value: '${clean.percent}%',
          ),
      ],
    );
  }

  Widget _row({
    required String title,
    required String subtitle,
    required String value,
    String? unit,
  }) {
    return ListRow(
      title: title,
      subtitle: subtitle,
      trailing: LeadValue(value: value, unit: unit),
    );
  }
}
