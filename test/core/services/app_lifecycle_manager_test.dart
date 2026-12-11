import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/core/services/app_lifecycle_manager.dart';

/// A screen lock that answers a moment later, like the platform does.
class _SlowScreenLock extends AppLifecycleManager {
  _SlowScreenLock(super.ref);

  bool on = false;

  @override
  Future<bool> readScreenLock() async {
    await Future<void>.delayed(Duration.zero);
    return on;
  }

  @override
  Future<void> writeScreenLock(bool keepOn) async {
    await Future<void>.delayed(Duration.zero);
    on = keepOn;
  }
}

final _managerProvider = Provider<_SlowScreenLock>(_SlowScreenLock.new);

void main() {
  late _SlowScreenLock manager;

  setUp(() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    manager = container.read(_managerProvider);
  });

  test('a quick hide and return keeps the screen on during a session',
      () async {
    await manager.onTrainingStarted('forma');
    expect(manager.on, isTrue);

    // Called without waiting, as the app lifecycle observer does
    final paused = manager.onAppPaused();
    final resumed = manager.onAppResumed();
    await Future.wait([paused, resumed]);

    expect(manager.on, isTrue);
  });

  test('leaving the app lets the screen lock', () async {
    await manager.onTrainingStarted('forma');
    await manager.onAppPaused();
    expect(manager.on, isFalse);
  });

  test('returning with no session leaves the screen free', () async {
    await manager.onAppPaused();
    await manager.onAppResumed();
    expect(manager.on, isFalse);
  });

  test('a session that stops while the app returns ends with the screen free',
      () async {
    await manager.onTrainingStarted('forma');
    final resumed = manager.onAppResumed();
    final stopped = manager.onTrainingStopped();
    await Future.wait([resumed, stopped]);
    expect(manager.on, isFalse);
  });
}
