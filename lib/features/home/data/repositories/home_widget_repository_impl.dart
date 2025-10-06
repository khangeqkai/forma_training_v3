import '../../domain/entities/home_widget_entity.dart';
import '../../domain/repositories/home_widget_repository.dart';
import '../../domain/services/home_widget_order_service.dart';
import '../datasources/home_widget_local_datasource.dart';

/// Implementation of HomeWidgetRepository using local data source
class HomeWidgetRepositoryImpl implements HomeWidgetRepository {
  final HomeWidgetOrderService _orderService;

  const HomeWidgetRepositoryImpl({
    required HomeWidgetOrderService orderService,
  }) : _orderService = orderService;

  @override
  Future<List<HomeWidgetEntity>> getHomeWidgets() async {
    try {
      // Get saved order from local storage
      final savedOrder = await HomeWidgetLocalDataSource.getHomeWidgetOrder();

      // Validate and sanitize the saved order
      final validatedOrder = _orderService.validateAndSanitizeOrder(savedOrder);

      // Convert ordered IDs to widget entities
      return _orderService.orderedIdsToWidgets(validatedOrder);
    } catch (e) {
      // If anything fails, return default widgets
      return HomeWidgetEntity.defaultWidgets;
    }
  }

  @override
  Future<bool> saveHomeWidgetOrder(List<HomeWidgetEntity> widgets) async {
    try {
      // Convert widgets to ordered ID list
      final orderedIds = _orderService.widgetsToOrderedIds(widgets);

      // Validate the order before saving
      if (!_orderService.isValidWidgetOrder(orderedIds)) {
        return false;
      }

      // Save to local storage
      await HomeWidgetLocalDataSource.setHomeWidgetOrder(orderedIds);

      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> resetToDefaultOrder() async {
    try {
      await HomeWidgetLocalDataSource.clearHomeWidgetOrder();
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> hasCustomOrder() async {
    try {
      return await HomeWidgetLocalDataSource.hasCustomOrder();
    } catch (e) {
      return false;
    }
  }
}
