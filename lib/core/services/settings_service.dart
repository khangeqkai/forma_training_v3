import 'package:shared_preferences/shared_preferences.dart';
import 'logger_service.dart';

class SettingsService {
  static const String _isMetricUnitsKey = 'is_metric_units';
  
  static SharedPreferences? _prefs;
  
  static Future<void> init() async {
    LoggerService.logSystemAction(
      action: 'settings_service_init',
      feature: 'profile',
      result: 'initiated',
    );
    
    try {
      _prefs = await SharedPreferences.getInstance();
      
      LoggerService.logSystemAction(
        action: 'settings_service_init',
        feature: 'profile',
        result: 'success',
        context: {'has_existing_prefs': _prefs!.getKeys().isNotEmpty},
      );
    } catch (e, stackTrace) {
      LoggerService.logError(
        action: 'settings_service_init',
        feature: 'profile',
        errorMessage: 'Failed to initialize SharedPreferences',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
  
  static Future<bool> getIsMetricUnits() async {
    LoggerService.logSystemAction(
      action: 'get_unit_preference',
      feature: 'profile',
      result: 'initiated',
    );
    
    await _ensureInitialized();
    final isMetric = _prefs!.getBool(_isMetricUnitsKey) ?? true; // Default to metric
    
    LoggerService.logSystemAction(
      action: 'get_unit_preference',
      feature: 'profile',
      result: 'success',
      context: {
        'units': isMetric ? 'metric' : 'imperial',
        'is_default_value': !_prefs!.containsKey(_isMetricUnitsKey),
      },
    );
    
    return isMetric;
  }
  
  static Future<void> setIsMetricUnits(bool isMetric) async {
    final previousValue = _prefs?.getBool(_isMetricUnitsKey);
    
    LoggerService.logUserAction(
      action: 'change_unit_preference',
      feature: 'profile',
      context: {
        'new_units': isMetric ? 'metric' : 'imperial',
        'previous_units': previousValue != null 
            ? (previousValue ? 'metric' : 'imperial') 
            : 'not_set',
        'is_toggle': previousValue != null && previousValue != isMetric,
      },
    );
    
    await _ensureInitialized();
    
    try {
      await _prefs!.setBool(_isMetricUnitsKey, isMetric);
      
      LoggerService.logBusinessEvent(
        event: 'unit_preference_saved',
        feature: 'profile',
        result: 'success',
        context: {
          'units': isMetric ? 'metric' : 'imperial',
          'was_changed': previousValue != isMetric,
        },
      );
    } catch (e, stackTrace) {
      LoggerService.logError(
        action: 'change_unit_preference',
        feature: 'profile',
        errorMessage: 'Failed to save unit preference',
        error: e,
        stackTrace: stackTrace,
        context: {
          'attempted_units': isMetric ? 'metric' : 'imperial',
        },
      );
      rethrow;
    }
  }
  
  static Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      LoggerService.debug('SettingsService: SharedPreferences not initialized, initializing now');
      await init();
    }
  }
}