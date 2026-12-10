import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/device/domain/services/training_stream_watchdog.dart';

/// A live stream that stops sending packets must be noticed: first the
/// reading is out of date (nothing may be counted from it), then the stream
/// is dead. Otherwise a session runs its timer with no data (seen in Bluefy).
void main() {
  final start = DateTime(2026, 12, 10, 12);
  const step = TrainingStreamWatchdog.checkInterval;

  /// Check every [step] from [from] up to [until]; the last result.
  TrainingStreamCheck checkUntil(
      TrainingStreamWatchdog watchdog, DateTime from, Duration until) {
    var result = TrainingStreamCheck.live;
    for (var t = step; t <= until; t += step) {
      result = watchdog.check(from.add(t));
    }
    return result;
  }

  test('live while packets keep arriving', () {
    final watchdog = TrainingStreamWatchdog()..watch(start);

    for (var t = step; t <= const Duration(seconds: 30); t += step) {
      watchdog.packetArrived(start.add(t));
      expect(watchdog.check(start.add(t)), TrainingStreamCheck.live);
    }
  });

  test('stale after a short gap, silent after the limit', () {
    final watchdog = TrainingStreamWatchdog()..watch(start);

    expect(checkUntil(watchdog, start, TrainingStreamWatchdog.staleAfter),
        TrainingStreamCheck.live);
    expect(
        checkUntil(watchdog, start, TrainingStreamWatchdog.staleAfter + step),
        TrainingStreamCheck.stale);
    expect(
        checkUntil(watchdog, start, TrainingStreamWatchdog.silenceLimit + step),
        TrainingStreamCheck.silent);
  });

  test('a packet after a gap is live again', () {
    final watchdog = TrainingStreamWatchdog()..watch(start);
    final gap = start.add(const Duration(seconds: 1));

    checkUntil(watchdog, start, const Duration(seconds: 1));
    watchdog.packetArrived(gap);
    expect(watchdog.check(gap.add(step)), TrainingStreamCheck.live);
  });

  test('a frozen app is not silence from the device', () {
    final watchdog = TrainingStreamWatchdog()..watch(start);

    // Phone locked for a minute: no checks ran, then the app wakes up
    final wake = start.add(const Duration(minutes: 1));
    expect(watchdog.check(wake), TrainingStreamCheck.live);

    // Silence after waking is still caught
    expect(
        checkUntil(watchdog, wake, TrainingStreamWatchdog.silenceLimit + step),
        TrainingStreamCheck.silent);
  });

  test('reports live once stopped, until watched again', () {
    final watchdog = TrainingStreamWatchdog()
      ..watch(start)
      ..stop();

    expect(checkUntil(watchdog, start, const Duration(seconds: 10)),
        TrainingStreamCheck.live);
    expect(watchdog.isWatching, isFalse);

    final restart = start.add(const Duration(seconds: 10));
    watchdog.watch(restart);
    expect(
        checkUntil(
            watchdog, restart, TrainingStreamWatchdog.silenceLimit + step),
        TrainingStreamCheck.silent);
  });
}
