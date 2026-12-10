import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/train/domain/entities/max_pull_session_entity.dart';
import 'package:forma_training/features/train/domain/entities/repetition_entity.dart';
import 'package:forma_training/features/train/domain/services/max_pull_statistics_service.dart';
import 'package:forma_training/features/train/domain/services/target_load_resolver.dart';

MaxPullSessionEntity _maxPull(DateTime at, double left, double right) =>
    MaxPullSessionEntity(
      id: '$at',
      userId: 'u',
      sessionRating: 'moderate',
      maxPullLeft: left,
      maxPullRight: right,
      workloadLeft: 0,
      workloadRight: 0,
      createdAt: at,
      updatedAt: at,
    );

void main() {
  test('manual targets are already kg', () {
    expect(
      TargetLoadResolver.toKg(
          mode: TargetPowerMode.manual,
          targetLoad: 20,
          hand: RepetitionType.left),
      20,
    );
  });

  test('a percent is taken of that hand\'s max', () {
    const maxes = HandMaxes(left: 40, right: 50);
    expect(
      TargetLoadResolver.toKg(
          mode: TargetPowerMode.percentMaxPull,
          targetLoad: 50,
          hand: RepetitionType.right,
          maxes: maxes),
      25,
    );
  });

  test('a missing or untested (0) max is an error, never the percent as kg',
      () {
    const maxes = HandMaxes(left: 0, right: 50);
    expect(
      () => TargetLoadResolver.toKg(
          mode: TargetPowerMode.percentMaxPull,
          targetLoad: 50,
          hand: RepetitionType.left,
          maxes: maxes),
      throwsA(isA<TargetMaxMissing>()),
    );
  });

  test("today's max is per hand", () {
    final now = DateTime.now();
    final stats = MaxPullStatisticsService().calculateStatistics([
      _maxPull(now, 30, 0), // left only today
      _maxPull(now.subtract(const Duration(days: 3)), 35, 45),
    ]);
    final today =
        TargetLoadResolver.liveMaxes(TargetPowerMode.percentTodaysMaxPull, stats)!;
    expect(today.forHand(RepetitionType.left), 30);
    // The right hand was not tested today: no max, not the left hand's
    expect(today.forHand(RepetitionType.right), isNull);
  });
}
