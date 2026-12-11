import '../entities/home_widget_entity.dart';

/// Service for managing home widget ordering logic and validation
class HomeWidgetOrderService {
  const HomeWidgetOrderService();

  /// Default widget IDs in their original order
  static const List<String> defaultOrder = [
    'best_max_pull',
    'max_pull_chart',
    'session_rating_chart',
    'device_usage_chart',
    'hand_gap',
    'training_load',
    'effort_signal',
    'all_time',
  ];

  /// Validates and sanitizes widget order list
  /// Ensures all default widgets are present and removes any unknown widgets
  List<String> validateAndSanitizeOrder(List<String>? savedOrder) {
    if (savedOrder == null || savedOrder.isEmpty) {
      return List.from(defaultOrder);
    }

    // Start with saved order
    final sanitizedOrder = <String>[];

    // Add saved widgets that exist in default widgets
    for (final widgetId in savedOrder) {
      if (defaultOrder.contains(widgetId) &&
          !sanitizedOrder.contains(widgetId)) {
        sanitizedOrder.add(widgetId);
      }
    }

    // Add any missing default widgets at the end
    for (final defaultWidgetId in defaultOrder) {
      if (!sanitizedOrder.contains(defaultWidgetId)) {
        sanitizedOrder.add(defaultWidgetId);
      }
    }

    return sanitizedOrder;
  }

  /// Reorders widgets based on new index positions
  /// Returns new ordered list of widget entities
  List<HomeWidgetEntity> reorderWidgets(
    List<HomeWidgetEntity> widgets,
    int oldIndex,
    int newIndex,
  ) {
    // Create mutable copy
    final reorderedWidgets = List<HomeWidgetEntity>.from(widgets);

    // Remove item from old position
    final item = reorderedWidgets.removeAt(oldIndex);

    // Insert at new position
    reorderedWidgets.insert(newIndex, item);

    // Update order indices
    final updatedWidgets = <HomeWidgetEntity>[];
    for (int i = 0; i < reorderedWidgets.length; i++) {
      updatedWidgets.add(reorderedWidgets[i].withOrder(i));
    }

    return updatedWidgets;
  }

  /// Converts widget entities to ordered ID list for persistence
  List<String> widgetsToOrderedIds(List<HomeWidgetEntity> widgets) {
    // Sort by order index first, then extract IDs
    final sortedWidgets = List<HomeWidgetEntity>.from(widgets)
      ..sort((a, b) => a.order.compareTo(b.order));

    return sortedWidgets.map((widget) => widget.id).toList();
  }

  /// Converts ordered ID list to widget entities with proper ordering
  List<HomeWidgetEntity> orderedIdsToWidgets(List<String> orderedIds) {
    final allWidgets = HomeWidgetEntity.defaultWidgets;
    final orderedWidgets = <HomeWidgetEntity>[];

    // Create ordered list based on saved order
    for (int i = 0; i < orderedIds.length; i++) {
      final widgetId = orderedIds[i];
      final defaultWidget = allWidgets.firstWhere(
        (widget) => widget.id == widgetId,
        orElse: () => throw ArgumentError('Unknown widget ID: $widgetId'),
      );

      // Create widget with updated order index
      orderedWidgets.add(defaultWidget.withOrder(i));
    }

    return orderedWidgets;
  }

  /// Validates that widget order contains exactly the expected widgets
  bool isValidWidgetOrder(List<String> widgetOrder) {
    if (widgetOrder.length != defaultOrder.length) {
      return false;
    }

    for (final expectedId in defaultOrder) {
      if (!widgetOrder.contains(expectedId)) {
        return false;
      }
    }

    // Check for duplicates
    return widgetOrder.toSet().length == widgetOrder.length;
  }
}
