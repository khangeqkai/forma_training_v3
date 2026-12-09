import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/home/domain/services/training_load_service.dart';

import 'home_insight_fixtures.dart';

void main() {
  const service = TrainingLoadService();
  // Wall-clock time, as training sessions are stored.
  final now = DateTime(2026, 12, 8, 18, 0);

  test('adds up the last 7 days per hand and counts sessions', () {
    final load = service.calculate([
      performance(
          id: 'a',
          completedAt: now.subtract(const Duration(hours: 1)),
          leftSeconds: 63,
          rightSeconds: 56),
      performance(
          id: 'b',
          completedAt: now.subtract(const Duration(days: 3)),
          leftSeconds: 270,
          rightSeconds: 270),
    ], now);

    expect(load.leftSeconds, 333);
    expect(load.rightSeconds, 326);
    expect(load.sessionCount, 2);
    expect(load.weeklySeconds.last, 659);
  });

  test('puts older sessions in their own 7-day window, oldest first', () {
    final load = service.calculate([
      performance(
          id: 'w0',
          completedAt: now.subtract(const Duration(days: 1)),
          leftSeconds: 10,
          rightSeconds: 10),
      // Exactly 7 days old belongs to the window before.
      performance(
          id: 'w1',
          completedAt: now.subtract(const Duration(days: 7)),
          leftSeconds: 30,
          rightSeconds: 30),
      performance(
          id: 'w6',
          completedAt: now.subtract(const Duration(days: 45)),
          leftSeconds: 5,
          rightSeconds: 5),
    ], now);

    expect(load.weeklySeconds, [10, 0, 0, 0, 0, 60, 20]);
    expect(load.sessionCount, 1);
    expect(load.leftSeconds, 10);
  });

  test('ignores sessions outside the 7 windows and in the future', () {
    final load = service.calculate([
      performance(
          id: 'old', completedAt: now.subtract(const Duration(days: 49))),
      performance(
          id: 'future', completedAt: now.add(const Duration(minutes: 5))),
    ], now);

    expect(load.weeklySeconds.every((s) => s == 0), isTrue);
    expect(load.hasAnyTraining, isFalse);
    expect(load.sessionCount, 0);
  });

  test('uses the hands\' time under load, which leaves skipped reps out', () {
    // secondsUnderLoad excludes skipped reps (SessionPerformanceCalculator);
    // the load card adds exactly those numbers.
    final load = service.calculate([
      performance(completedAt: now, leftSeconds: 0, rightSeconds: 14),
    ], now);
    expect(load.leftSeconds, 0);
    expect(load.totalSeconds, 14);
  });
}
