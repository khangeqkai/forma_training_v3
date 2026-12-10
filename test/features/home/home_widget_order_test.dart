import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/home/domain/entities/home_widget_entity.dart';
import 'package:forma_training/features/home/domain/repositories/home_widget_repository.dart';
import 'package:forma_training/features/home/presentation/controllers/home_widget_controller.dart';
import 'package:forma_training/features/home/presentation/providers/home_widget_providers.dart';

/// Answers each save only when the test completes it.
class _Repository implements HomeWidgetRepository {
  final saves = <(List<HomeWidgetEntity>, Completer<bool>)>[];

  @override
  Future<bool> saveHomeWidgetOrder(List<HomeWidgetEntity> widgets) {
    final done = Completer<bool>();
    saves.add((widgets, done));
    return done.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repository;
  late HomeWidgetController controller;
  final cards = HomeWidgetEntity.defaultWidgets;

  setUp(() {
    repository = _Repository();
    final container = ProviderContainer(overrides: [
      homeWidgetRepositoryProvider.overrideWithValue(repository),
    ]);
    addTearDown(container.dispose);
    controller = container.read(homeWidgetControllerProvider.notifier);
  });

  test('moving counts indexes the way ReorderableList does', () {
    // Dragging the first card below the second: newIndex is 2.
    final moved = controller.moved(cards, 0, 2);
    expect(moved.map((c) => c.id),
        [cards[1].id, cards[0].id, ...cards.skip(2).map((c) => c.id)]);
  });

  test('a card dropped during a save is saved after it, not refused',
      () async {
    final first = controller.moved(cards, 0, 2);
    final second = controller.moved(first, 1, 0);

    final firstSave = controller.saveOrder(first);
    final secondSave = controller.saveOrder(second);
    await pumpEventQueue();
    expect(repository.saves, hasLength(1), reason: 'one save at a time');

    repository.saves.single.$2.complete(true);
    expect(await firstSave, isTrue);
    await pumpEventQueue();
    expect(repository.saves, hasLength(2));
    expect(repository.saves.last.$1, second);

    repository.saves.last.$2.complete(true);
    expect(await secondSave, isTrue);
  });

  test('a failed save is reported, and the next one still runs', () async {
    final failed = controller.saveOrder(cards);
    final next = controller.saveOrder(cards.reversed.toList());
    await pumpEventQueue();
    repository.saves.single.$2.complete(false);
    expect(await failed, isFalse);

    await pumpEventQueue();
    repository.saves.last.$2.complete(true);
    expect(await next, isTrue);
  });
}
