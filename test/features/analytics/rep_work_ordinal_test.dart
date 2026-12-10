import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/services/rep_hand_resolver.dart';

import 'insight_fixtures.dart';

void main() {
  const resolver = RepHandResolver();
  final plan = powerPlan();

  // Set 1 is: work, rest, work, rest, work ... so stored rep_index 3 is the
  // second work rep, and 5 the third.
  test('stored rep index counts rests, the ordinal does not', () {
    expect(resolver.workOrdinal(plan, 1, 1), 1);
    expect(resolver.workOrdinal(plan, 1, 3), 2);
    expect(resolver.workOrdinal(plan, 1, 5), 3);
    expect(resolver.workOrdinal(plan, 2, 3), 2);
  });

  test('a rep outside the plan is an error', () {
    expect(() => resolver.workOrdinal(plan, 9, 1), throwsFormatException);
    expect(() => resolver.workOrdinal(plan, 1, 99), throwsFormatException);
  });

  test('session resolves the work rep number of a recorded rep', () {
    final session = powerSession(id: 's', completedAt: DateTime(2026, 12, 1));
    final reps = powerBreakdowns('s', plan);
    for (final rep in reps) {
      if (rep.isRestRep) continue;
      expect(session.workRepNumber(rep),
          resolver.workOrdinal(plan, rep.setIndex, rep.repIndex));
    }
  });
}
