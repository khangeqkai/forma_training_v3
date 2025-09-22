import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';

class MaxPullChartSettingsDataSource {
  static const String _dateRangeKey = 'max_pull_chart_date_range';
  static const String _selectedDevicesKey = 'max_pull_chart_selected_devices';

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

  /// Saves the selected device IDs
  Future<void> saveSelectedDevices(List<String> deviceIds) async {
    await _prefs.setStringList(_selectedDevicesKey, deviceIds);
  }

  /// Loads the saved device IDs, returns empty list if not set
  List<String> loadSelectedDevices() {
    return _prefs.getStringList(_selectedDevicesKey) ?? [];
  }

  /// Clears all saved settings
  Future<void> clearSettings() async {
    await _prefs.remove(_dateRangeKey);
    await _prefs.remove(_selectedDevicesKey);
  }

  /// Checks if settings have been saved before
  bool hasSettings() {
    return _prefs.containsKey(_dateRangeKey) ||
           _prefs.containsKey(_selectedDevicesKey);
  }
}