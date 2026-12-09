import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/training_breakdown_analytics_entity.dart';
import 'package:forma_training/features/analytics/domain/services/rep_hand_resolver.dart';
import 'package:forma_training/features/analytics/domain/services/session_performance_calculator.dart';

import 'insight_fixtures.dart';

void main() {
  const resolver = RepHandResolver();
  const calculator = SessionPerformanceCalculator();

  group('RepHandResolver', () {
    final plan = powerPlan();
    final rows = powerBreakdowns('s-1', plan);

    test('rep_index counts rests, so work reps alternate hands', () {
      // Set 1: L, rest, R, rest, L ...
      expect(resolver.handOf(plan, rows[0]), TrainingHand.left);
      expect(resolver.handOf(plan, rows[2]), TrainingHand.right);
      expect(resolver.handOf(plan, rows[4]), TrainingHand.left);
    });

    test('a rep recorded where the plan has a rest is an error', () {
      final rest = rows[1];
      final asWork = TrainingBreakdownAnalyticsEntity(
        id: rest.id,
        userId: rest.userId,
        sessionId: rest.sessionId,
        setIndex: rest.setIndex,
        repIndex: rest.repIndex,
        repType: 'work',
        actualDurationSeconds: 7,
        timeAboveTargetSeconds: 7,
        repOutcome: 'success',
        startedAt: rest.startedAt,
        completedAt: rest.completedAt,
        createdAt: rest.createdAt,
      );
      expect(() => resolver.plannedRep(plan, asWork), throwsFormatException);
    });

    test('a rep outside the plan is an error', () {
      final last = rows.last;
      final beyond = TrainingBreakdownAnalyticsEntity(
        id: 'x',
        userId: last.userId,
        sessionId: last.sessionId,
        setIndex: 4,
        repIndex: 1,
        repType: 'work',
        actualDurationSeconds: 7,
        timeAboveTargetSeconds: 7,
        repOutcome: 'success',
        startedAt: last.startedAt,
        completedAt: last.completedAt,
        createdAt: last.createdAt,
      );
      expect(() => resolver.plannedRep(plan, beyond), throwsFormatException);
    });
  });

  group('SessionPerformanceCalculator', () {
    final plan = powerPlan();
    final session =
        powerSession(id: 's-1', completedAt: DateTime(2026, 12, 8, 18));

    test('splits reps, force and failures by hand', () {
      final rows = powerBreakdowns(
        's-1',
        plan,
        force: (set, rep) => rep.isOdd ? 34 : 32,
        failed: {(3, 5)},
      );
      final result = calculator.calculate(session, rows);

      expect(result.profileId, 'p-power');
      expect(result.deviceId, 'd-1');
      expect(result.left.repsPlanned, 9);
      expect(result.right.repsPlanned, 9);
      expect(result.left.repsDone, 8);
      expect(result.right.repsDone, 9);
      expect(result.left.avgForceKg, 34);
      expect(result.right.avgForceKg, 32);
      expect(result.left.failedReps.single.setNumber, 3);
      expect(result.left.failedReps.single.repNumber, 5);
      expect(result.restBetweenSetsSeconds, 120);
      expect(result.sets, hasLength(3));
      expect(result.sets.first.reps, hasLength(6));
    });

    test('on target is time above target over work time', () {
      final rows = powerBreakdowns('s-1', plan, failed: {(1, 1)});
      // 17 reps x 7 s above, 1 rep x 3 s above, over 18 x 7 s.
      final result = calculator.calculate(session, rows);
      expect(result.onTargetPct, closeTo((17 * 7 + 3) / (18 * 7) * 100, 0.01));
    });

    test('skipped reps add no force and no time under load', () {
      final rows =
          powerBreakdowns('s-1', plan, force: (_, __) => 30, skipped: {(2, 1)});
      final result = calculator.calculate(session, rows);
      expect(result.left.secondsUnderLoad, 8 * 7);
      expect(result.right.secondsUnderLoad, 9 * 7);
      expect(result.left.avgForceKg, 30);
    });

    test('ignores reps of other sessions', () {
      final rows = [
        ...powerBreakdowns('s-1', plan, force: (_, __) => 30),
        ...powerBreakdowns('s-2', plan, force: (_, __) => 50),
      ];
      expect(calculator.calculate(session, rows).left.avgForceKg, 30);
    });
  });
}
