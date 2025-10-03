import 'package:shared_preferences/shared_preferences.dart';

/// Service to manage local user preferences for training profile display order
/// Order is stored locally per device and NOT synced to database
class TrainingProfileOrderService {
  static const String _orderKeyPrefix = 'training_profile_order_';

  /// Get the saved order for a user's training profiles
  /// Returns a list of profile IDs in the order they should be displayed
  /// Returns null if no custom order has been saved
  Future<List<String>?> getProfileOrder(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_orderKeyPrefix$userId';
    final orderJson = prefs.getStringList(key);
    return orderJson;
  }

  /// Save the display order for a user's training profiles
  /// profileIds should be a list of profile IDs in the desired display order
  Future<bool> saveProfileOrder(String userId, List<String> profileIds) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_orderKeyPrefix$userId';
    return await prefs.setStringList(key, profileIds);
  }

  /// Clear the saved order for a user (revert to default sorting)
  Future<bool> clearProfileOrder(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_orderKeyPrefix$userId';
    return await prefs.remove(key);
  }
}
