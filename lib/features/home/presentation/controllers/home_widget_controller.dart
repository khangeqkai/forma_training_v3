import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/home_widget_entity.dart';
import '../providers/home_widget_providers.dart';

part 'home_widget_controller.g.dart';

/// Moves and saves the order of the Home cards. Saves run one after
/// another, so a card dropped while the last order is still saving is
/// saved after it rather than refused.
@Riverpod(keepAlive: true)
class HomeWidgetController extends _$HomeWidgetController {
  @override
  void build() {}

  Future<void> _lastSave = Future.value();

  /// [widgets] with the card at [oldIndex] moved to [newIndex], counted the
  /// way `ReorderableList.onReorder` counts.
  List<HomeWidgetEntity> moved(
    List<HomeWidgetEntity> widgets,
    int oldIndex,
    int newIndex,
  ) =>
      ref.read(homeWidgetOrderServiceProvider).reorderWidgets(
            widgets,
            oldIndex,
            newIndex > oldIndex ? newIndex - 1 : newIndex,
          );

  /// Saves [widgets] as the Home order once earlier saves are done.
  /// Whether it was saved.
  Future<bool> saveOrder(List<HomeWidgetEntity> widgets) {
    final save = _lastSave.then(
      (_) => ref.read(homeWidgetRepositoryProvider).saveHomeWidgetOrder(widgets),
    );
    _lastSave = save.then((_) {}, onError: (_) {});
    return save;
  }
}
