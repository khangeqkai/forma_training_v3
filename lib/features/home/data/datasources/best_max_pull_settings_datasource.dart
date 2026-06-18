import 'package:shared_preferences/shared_preferences.dart';

class BestMaxPullSettingsDataSource {
  static const String _selectedDeviceKey = 'best_max_pull_selected_device';

  final SharedPreferences _prefs;

  BestMaxPullSettingsDataSource(this._prefs);

  /// Saves the selected device ID (single device)
  Future<void> saveSelectedDevice(String? deviceId) async {
    if (deviceId == null) {
      await _prefs.remove(_selectedDeviceKey);
    } else {
      await _prefs.setString(_selectedDeviceKey, deviceId);
    }
  }

  /// Loads the saved device ID, returns null if not set
  String? loadSelectedDevice() {
    return _prefs.getString(_selectedDeviceKey);
  }

  /// Clears all saved settings
  Future<void> clearSettings() async {
    await _prefs.remove(_selectedDeviceKey);
  }

  /// Checks if settings have been saved before
  bool hasSettings() {
    return _prefs.containsKey(_selectedDeviceKey);
  }
}
