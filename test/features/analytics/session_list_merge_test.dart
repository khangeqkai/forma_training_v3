import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/services/session_list_merge.dart';
import 'package:forma_training/features/train/domain/entities/max_pull_session_entity.dart';

import 'insight_fixtures.dart';

MaxPullSessionEntity _maxPull(String id, DateTime at) => MaxPullSessionEntity(
      id: id,
      userId: 'u',
      sessionRating: 'moderate',
      maxPullLeft: 40,
      maxPullRight: 40,
      workloadLeft: 0,
      workloadRight: 0,
      createdAt: at,
      updatedAt: at,
    );

DateTime _h(int hour) => DateTime(2026, 12, 10, hour);

List<String> _ids(MergedSessionList merged) => [
      for (final e in merged.entries)
        switch (e) {
          MaxPullEntry(:final session) => session.id,
          TrainingEntry(:final session) => session.id,
        },
    ];

void main() {
  group('MergedSessionList', () {
    test('complete lists merge newest first', () {
      final merged = MergedSessionList.of(
        maxPulls: [_maxPull('m10', _h(10)), _maxPull('m6', _h(6))],
        moreMaxPulls: false,
        trainings: [
          powerSession(id: 't8', completedAt: _h(8)),
          powerSession(id: 't4', completedAt: _h(4)),
        ],
        moreTrainings: false,
      );
      expect(_ids(merged), ['m10', 't8', 'm6', 't4']);
      expect(merged.hasMore, isFalse);
    });

    test('rows older than an unfinished list wait for its next page', () {
      final merged = MergedSessionList.of(
        maxPulls: [_maxPull('m10', _h(10)), _maxPull('m8', _h(8))],
        moreMaxPulls: true,
        trainings: [
          powerSession(id: 't9', completedAt: _h(9)),
          powerSession(id: 't2', completedAt: _h(2)),
        ],
        moreTrainings: false,
      );
      // An unloaded max pull could fall between 8 and 2
      expect(_ids(merged), ['m10', 't9', 'm8']);
      expect(merged.loadMoreMaxPulls, isTrue);
      expect(merged.loadMoreTrainings, isFalse);
    });

    test('with both unfinished, the list ending later loads first', () {
      final merged = MergedSessionList.of(
        maxPulls: [_maxPull('m10', _h(10)), _maxPull('m3', _h(3))],
        moreMaxPulls: true,
        trainings: [
          powerSession(id: 't9', completedAt: _h(9)),
          powerSession(id: 't7', completedAt: _h(7)),
        ],
        moreTrainings: true,
      );
      expect(_ids(merged), ['m10', 't9', 't7']);
      expect(merged.loadMoreTrainings, isTrue);
      expect(merged.loadMoreMaxPulls, isFalse);
    });
  });
}
