import 'package:shared_preferences/shared_preferences.dart';

/// Local data source for endurance profile order persistence using SharedPreferences
class EnduranceProfileOrderDataSource {
  static const String _enduranceProfileOrderKey = 'endurance_profile_order';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      rethrow;
    }
  }

  /// Gets the saved endurance profile order for a specific user
  /// Returns null if no order has been saved
  static Future<List<String>?> getEnduranceProfileOrder(String userId) async {
    await _ensureInitialized();
    
    try {
      final key = '${_enduranceProfileOrderKey}_$userId';
      final orderStrings = _prefs!.getStringList(key);
      return orderStrings;
    } catch (e) {
      // Return null if there's an error reading from SharedPreferences
      return null;
    }
  }

  /// Saves the endurance profile order for a specific user
  /// Throws exception if save fails
  static Future<void> setEnduranceProfileOrder(String userId, List<String> profileOrder) async {
    await _ensureInitialized();

    try {
      final key = '${_enduranceProfileOrderKey}_$userId';
      await _prefs!.setStringList(key, profileOrder);
    } catch (e) {
      rethrow;
    }
  }

  /// Clears the saved endurance profile order for a specific user (resets to default)
  /// Useful for troubleshooting or user preference reset
  static Future<void> clearEnduranceProfileOrder(String userId) async {
    await _ensureInitialized();

    try {
      final key = '${_enduranceProfileOrderKey}_$userId';
      await _prefs!.remove(key);
    } catch (e) {
      rethrow;
    }
  }

  /// Checks if endurance profile order has been customized for a specific user
  /// Returns true if user has saved a custom order
  static Future<bool> hasCustomOrder(String userId) async {
    await _ensureInitialized();
    
    try {
      final key = '${_enduranceProfileOrderKey}_$userId';
      return _prefs!.containsKey(key);
    } catch (e) {
      return false;
    }
  }

  /// Ensures SharedPreferences is initialized before use
  static Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await init();
    }
  }
}