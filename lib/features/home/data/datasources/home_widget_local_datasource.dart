import 'package:shared_preferences/shared_preferences.dart';

/// Local data source for persisting home widget order
class HomeWidgetLocalDataSource {
  static const String _homeWidgetOrderKey = 'home_widget_order';

  /// Gets the saved home widget order from local storage
  static Future<List<String>> getHomeWidgetOrder() async {
    final prefs = await SharedPreferences.getInstance();
    final orderList = prefs.getStringList(_homeWidgetOrderKey);
    return orderList ?? [];
  }

  /// Saves the home widget order to local storage
  static Future<void> setHomeWidgetOrder(List<String> widgetOrder) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_homeWidgetOrderKey, widgetOrder);
  }

  /// Clears the saved home widget order (resets to default)
  static Future<void> clearHomeWidgetOrder() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_homeWidgetOrderKey);
  }

  /// Checks if user has a custom widget order saved
  static Future<bool> hasCustomOrder() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_homeWidgetOrderKey);
  }
}
