import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/theme/app_theme.dart';
import 'package:forma_training/features/analytics/domain/services/rep_hand_resolver.dart';
import 'package:forma_training/features/profile/presentation/controllers/profile_controller.dart';
import 'package:forma_training/features/stats/domain/entities/stats_entities.dart';
import 'package:forma_training/features/stats/domain/entities/stats_inputs.dart';
import 'package:forma_training/features/stats/presentation/providers/stats_providers.dart';
import 'package:forma_training/features/stats/presentation/stats_strings.dart';
import 'package:forma_training/features/stats/presentation/widgets/all_time_card.dart';
import 'package:forma_training/features/stats/presentation/widgets/your_numbers_cards.dart';

class _Metric extends ProfileController {
  @override
  ProfileState build() => const ProfileState(isMetricUnits: true);
}

const _totals = LifetimeTotals(
  secondsUnderLoad: 11520,
  workoutCount: 86,
  leftReps: 412,
  rightReps: 398,
  loadKgSeconds: 40000,
);

final _records = RecordsEntity(
  highestForce: ForceRecord(
      kg: 52.4,
      hand: TrainingHand.right,
      deviceName: 'Tension block 20 mm',
      at: DateTime(2026, 12, 2)),
  longestOnTarget: OnTargetRecord(
      seconds: 9.8, workoutName: 'Power 3×6', at: DateTime(2026, 11, 28)),
  mostRepeated: RepeatedWorkout(
      name: 'Power 3×6', runs: 24, firstRunAt: DateTime(2025, 10, 3)),
  cleanSessions: const CleanSessions(clean: 61, total: 86, bestRun: 7),
);

const _best = BestTimesEntity(
  timeOfDay: StrongestSlot(best: DayPart.afternoon, percentBySlot: {
    DayPart.morning: -3,
    DayPart.midday: -1,
    DayPart.afternoon: 4,
    DayPart.evening: 2,
  }),
  weekday: StrongestSlot(best: DateTime.wednesday, percentBySlot: {
    DateTime.monday: -2,
    DateTime.tuesday: 1,
    DateTime.wednesday: 5,
    DateTime.saturday: -1,
  }),
  mostTrainedWeekday: DateTime.tuesday,
  restBeforeRecord: RestBeforeRecord(daysOff: 2, matching: 5, records: 6),
  streak: TrainingStreak(longestWeeks: 12, currentWeeks: 3),
);

const _habits = SessionHabitsEntity(
  rests: RestHabit(plannedSeconds: 60, takenSeconds: 48, rests: 300),
  length:
      SessionLengthHabit(plannedSeconds: 1440, realSeconds: 1800, sessions: 40),
);

const _pullOrder = PullOrderStat(counts: [2, 6, 14, 2], leftOut: 1);

Widget _app(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
      profileControllerProvider.overrideWith(_Metric.new),
      lifetimeTotalsProvider.overrideWith((ref) async => _totals),
      statsRecordsProvider.overrideWith((ref) async => _records),
      bestTimesProvider.overrideWith((ref) async => _best),
      sessionHabitsProvider.overrideWith((ref) async => _habits),
      pullOrderStatProvider.overrideWith((ref) async => _pullOrder),
      ...overrides,
    ],
    child: MaterialApp(
      theme: AppTheme.build(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  // The narrowest phone the layout tests cover.
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(340, 3000);
    binding.platformDispatcher.views.first.devicePixelRatio = 1;
  });
  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  const runs = TrainingRuns(runs: [], unreadableCount: 0);
  const tests = MaxPullTestsRead(tests: [], unreadableCount: 0);

  testWidgets('every card fits a narrow phone', (tester) async {
    await tester
        .pumpWidget(_app(const YourNumbersCards(runs: runs, tests: tests)));
    await tester.pumpAndSettle();

    expect(find.text(StatsStrings.allTimeTitle), findsOneWidget);
    expect(find.text(StatsStrings.highestForce), findsOneWidget);
    expect(find.text(StatsStrings.timeOfDayTitle), findsOneWidget);
    expect(find.text('Afternoon'), findsNWidgets(2));
    expect(find.text(StatsStrings.weekdayTitle), findsOneWidget);
    expect(find.text(StatsStrings.restDaysTitle), findsOneWidget);
    expect(find.text(StatsStrings.streakTitle), findsOneWidget);
    expect(find.text(StatsStrings.restsTitle), findsOneWidget);
    expect(find.text(StatsStrings.lengthTitle), findsOneWidget);
    expect(find.text('3rd pull'), findsOneWidget);
    expect(find.text(StatsStrings.pullOrderLeftOut(1)), findsOneWidget);
    expect(find.text(StatsStrings.moreLater), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'a stat with too little data has no card, and says more will come',
      (tester) async {
    await tester.pumpWidget(_app(
      const YourNumbersCards(runs: runs, tests: tests),
      overrides: [
        bestTimesProvider.overrideWith((ref) async => const BestTimesEntity(
            streak: TrainingStreak(longestWeeks: 1, currentWeeks: 1))),
        pullOrderStatProvider.overrideWith((ref) async => null),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.text(StatsStrings.timeOfDayTitle), findsNothing);
    expect(find.text(StatsStrings.pullOrderTitle), findsNothing);
    expect(find.text(StatsStrings.streakTitle), findsOneWidget);
    expect(find.text(StatsStrings.moreLater), findsOneWidget);
  });

  testWidgets('the Home teaser shows the total and opens on tap',
      (tester) async {
    var opened = false;
    await tester.pumpWidget(
        _app(AllTimeCard(teaser: true, onTap: () => opened = true)));
    await tester.pumpAndSettle();

    expect(find.text(StatsStrings.allTimeSummary(86)), findsOneWidget);
    expect(find.text(StatsStrings.repsUnit), findsNothing);
    await tester.tap(find.text(StatsStrings.allTimeTitle));
    expect(opened, isTrue);
  });
}
