import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';

class MaxPullChartSettingsDataSource {
  static const String _dateRangeKey = 'max_pull_chart_date_range';
  static const String _selectedDeviceKey = 'max_pull_chart_selected_device';
  static const String _valueModeKey = 'max_pull_chart_value_mode';

  final SharedPreferences _prefs;

  MaxPullChartSettingsDataSource(this._prefs);

  /// Saves the selected date range
  Future<void> saveDateRange(MaxPullDateRange dateRange) async {
    await _prefs.setString(_dateRangeKey, dateRange.name);
  }

  /// Loads the saved date range, returns null if not set
  MaxPullDateRange? loadDateRange() {
    final savedValue = _prefs.getString(_dateRangeKey);
    if (savedValue == null) return null;

    try {
      return MaxPullDateRange.values.firstWhere(
        (range) => range.name == savedValue,
        orElse: () => MaxPullDateRange.last7Days,
      );
    } catch (e) {
      return MaxPullDateRange.last7Days;
    }
  }

  /// Saves whether the chart shows weight or % of body weight.
  Future<void> saveValueMode(MaxPullChartValueMode mode) async {
    await _prefs.setString(_valueModeKey, mode.name);
  }

  /// Loads the saved value mode; null if never saved or no longer known.
  MaxPullChartValueMode? loadValueMode() {
    final saved = _prefs.getString(_valueModeKey);
    for (final mode in MaxPullChartValueMode.values) {
      if (mode.name == saved) return mode;
    }
    return null;
  }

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
    await _prefs.remove(_dateRangeKey);
    await _prefs.remove(_selectedDeviceKey);
    await _prefs.remove(_valueModeKey);
  }

  /// Checks if settings have been saved before
  bool hasSettings() {
    return _prefs.containsKey(_dateRangeKey) ||
        _prefs.containsKey(_selectedDeviceKey);
  }
}
