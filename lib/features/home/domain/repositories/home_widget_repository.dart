import '../entities/home_widget_entity.dart';

/// Repository interface for managing home widget order
abstract class HomeWidgetRepository {
  /// Gets the ordered list of home widgets
  Future<List<HomeWidgetEntity>> getHomeWidgets();

  /// Saves the new home widget order
  Future<bool> saveHomeWidgetOrder(List<HomeWidgetEntity> widgets);

  /// Resets to default widget order
  Future<bool> resetToDefaultOrder();

  /// Checks if user has customized the widget order
  Future<bool> hasCustomOrder();
}
