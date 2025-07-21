import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _isMetricUnitsKey = 'is_metric_units';
  
  static SharedPreferences? _prefs;
  
  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      rethrow;
    }
  }
  
  static Future<bool> getIsMetricUnits() async {
    await _ensureInitialized();
    final isMetric = _prefs!.getBool(_isMetricUnitsKey) ?? true; // Default to metric
    return isMetric;
  }
  
  static Future<void> setIsMetricUnits(bool isMetric) async {
    await _ensureInitialized();
    
    try {
      await _prefs!.setBool(_isMetricUnitsKey, isMetric);
    } catch (e) {
      rethrow;
    }
  }
  
  static Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await init();
    }
  }
}