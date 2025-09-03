import 'package:shared_preferences/shared_preferences.dart';

/// Local data source for training profile order persistence
class TrainingProfileLocalDataSource {
  static const String _trainingProfileOrderKey = 'training_profile_order';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      rethrow;
    }
  }

  /// Gets the saved training profile order
  /// Returns null if no order has been saved
  static Future<List<String>?> getTrainingProfileOrder() async {
    await _ensureInitialized();
    
    try {
      final orderStrings = _prefs!.getStringList(_trainingProfileOrderKey);
      return orderStrings;
    } catch (e) {
      // Return null if there's an error reading from SharedPreferences
      return null;
    }
  }

  /// Saves the training profile order
  /// Throws exception if save fails
  static Future<void> setTrainingProfileOrder(List<String> profileOrder) async {
    await _ensureInitialized();

    try {
      await _prefs!.setStringList(_trainingProfileOrderKey, profileOrder);
    } catch (e) {
      rethrow;
    }
  }

  /// Clears the saved training profile order (resets to default)
  /// Useful for troubleshooting or user preference reset
  static Future<void> clearTrainingProfileOrder() async {
    await _ensureInitialized();

    try {
      await _prefs!.remove(_trainingProfileOrderKey);
    } catch (e) {
      rethrow;
    }
  }

  /// Checks if training profile order has been customized
  /// Returns true if user has saved a custom order
  static Future<bool> hasCustomOrder() async {
    await _ensureInitialized();
    
    try {
      return _prefs!.containsKey(_trainingProfileOrderKey);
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