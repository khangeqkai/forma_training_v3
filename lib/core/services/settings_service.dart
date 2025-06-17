import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _isMetricUnitsKey = 'is_metric_units';
  
  static SharedPreferences? _prefs;
  
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  static Future<bool> getIsMetricUnits() async {
    await _ensureInitialized();
    return _prefs!.getBool(_isMetricUnitsKey) ?? true; // Default to metric
  }
  
  static Future<void> setIsMetricUnits(bool isMetric) async {
    await _ensureInitialized();
    await _prefs!.setBool(_isMetricUnitsKey, isMetric);
  }
  
  static Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await init();
    }
  }
}