import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/home/domain/entities/effort_signal_entity.dart';
import 'package:forma_training/features/home/domain/services/effort_signal_service.dart';

import 'home_insight_fixtures.dart';

void main() {
  const service = EffortSignalService();
  final day = DateTime(2026, 12, 5, 18);

  DateTime daysAgo(int n) => day.subtract(Duration(days: n));

  test('three easy, on-target runs in a row suggest more load', () {
    final signal = service.evaluate([
      performance(
          id: 'c',
          completedAt: daysAgo(0),
          rating: 'very_easy',
          onTargetPct: 99),
      performance(
          id: 'b', completedAt: daysAgo(7), rating: 'easy', onTargetPct: 98),
      performance(
          id: 'a', completedAt: daysAgo(14), rating: 'easy', onTargetPct: 97),
    ], now: day);

    expect(signal, isNotNull);
    expect(signal!.kind, EffortSignalKind.readyForMore);
    expect(signal.profileId, 'p1');
    expect(signal.runs.map((r) => r.sessionId), ['c', 'b', 'a']);
  });

  test('an easy run below 95% on target breaks the signal', () {
    final signal = service.evaluate([
      performance(
          id: 'c', completedAt: daysAgo(0), rating: 'easy', onTargetPct: 99),
      performance(
          id: 'b', completedAt: daysAgo(7), rating: 'easy', onTargetPct: 94),
      performance(
          id: 'a', completedAt: daysAgo(14), rating: 'easy', onTargetPct: 97),
    ], now: day);
    expect(signal, isNull);
  });

  test('only the latest three runs count', () {
    final signal = service.evaluate([
      performance(id: 'd', completedAt: daysAgo(0), rating: 'moderate'),
      performance(
          id: 'c', completedAt: daysAgo(7), rating: 'easy', onTargetPct: 99),
      performance(
          id: 'b', completedAt: daysAgo(14), rating: 'easy', onTargetPct: 99),
      performance(
          id: 'a', completedAt: daysAgo(21), rating: 'easy', onTargetPct: 99),
    ], now: day);
    expect(signal, isNull);
  });

  test('hard runs that fall short suggest backing off', () {
    final signal = service.evaluate([
      performance(
          id: 'c',
          completedAt: daysAgo(0),
          rating: 'very_hard',
          onTargetPct: 70),
      performance(
          id: 'b',
          completedAt: daysAgo(3),
          rating: 'hard',
          onTargetPct: 90,
          failedReps: 2),
      performance(
          id: 'a', completedAt: daysAgo(6), rating: 'hard', onTargetPct: 60),
    ], now: day);
    expect(signal!.kind, EffortSignalKind.backOff);
  });

  test('hard runs that still went well are no signal', () {
    final signal = service.evaluate([
      performance(
          id: 'c', completedAt: daysAgo(0), rating: 'hard', onTargetPct: 96),
      performance(
          id: 'b', completedAt: daysAgo(3), rating: 'hard', onTargetPct: 70),
      performance(
          id: 'a', completedAt: daysAgo(6), rating: 'hard', onTargetPct: 60),
    ], now: day);
    expect(signal, isNull);
  });

  test('sessions without a profile id are never grouped', () {
    final signal = service.evaluate([
      for (var i = 0; i < 3; i++)
        performance(
            id: '$i',
            profileId: null,
            completedAt: daysAgo(i),
            rating: 'easy',
            onTargetPct: 99),
    ], now: day);
    expect(signal, isNull);
  });

  test('picks the workout trained most recently', () {
    final signal = service.evaluate([
      for (var i = 0; i < 3; i++)
        performance(
            id: 'old$i',
            profileId: 'old',
            profileName: 'Power',
            completedAt: daysAgo(20 + i),
            rating: 'easy',
            onTargetPct: 99),
      for (var i = 0; i < 3; i++)
        performance(
            id: 'new$i',
            profileId: 'new',
            profileName: 'Endurance',
            completedAt: daysAgo(i),
            rating: 'easy',
            onTargetPct: 99),
    ], now: day);
    expect(signal!.profileName, 'Endurance');
  });

  test('fewer than three runs is no signal', () {
    expect(
      service.evaluate([
        performance(
            id: 'b', completedAt: daysAgo(0), rating: 'easy', onTargetPct: 99),
        performance(
            id: 'a', completedAt: daysAgo(7), rating: 'easy', onTargetPct: 99),
      ], now: day),
      isNull,
    );
  });

  test('runs older than four weeks give no signal', () {
    final signal = service.evaluate([
      for (var i = 0; i < 3; i++)
        performance(
            id: 'r$i',
            completedAt: daysAgo(29 + 7 * i),
            rating: 'easy',
            onTargetPct: 99),
    ], now: day);
    expect(signal, isNull);
  });

  test('a plan edit between the runs gives no signal', () {
    final signal = service.evaluate([
      performance(
          id: 'c',
          completedAt: daysAgo(0),
          rating: 'easy',
          onTargetPct: 99,
          plan: 'percentMaxPull|left:30:45.0'),
      performance(
          id: 'b', completedAt: daysAgo(7), rating: 'easy', onTargetPct: 99),
      performance(
          id: 'a', completedAt: daysAgo(14), rating: 'easy', onTargetPct: 99),
    ], now: day);
    expect(signal, isNull);
  });

  test('runs of the same workout on different devices do not combine', () {
    final signal = service.evaluate([
      performance(
          id: 'c',
          completedAt: daysAgo(0),
          rating: 'easy',
          onTargetPct: 99,
          deviceId: 'd2'),
      performance(
          id: 'b', completedAt: daysAgo(7), rating: 'easy', onTargetPct: 99),
      performance(
          id: 'a', completedAt: daysAgo(14), rating: 'easy', onTargetPct: 99),
    ], now: day);
    expect(signal, isNull);
  });

  test('runs without a saved device never match', () {
    final signal = service.evaluate([
      for (final (i, id) in ['c', 'b', 'a'].indexed)
        performance(
            id: id,
            completedAt: daysAgo(i * 7),
            rating: 'easy',
            onTargetPct: 99,
            deviceId: null),
    ], now: day);
    expect(signal, isNull);
  });
}
