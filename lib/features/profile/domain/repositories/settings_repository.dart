/// Repository interface for managing user settings and preferences
abstract class SettingsRepository {
  /// Gets the current unit system preference
  /// Returns true for metric units, false for imperial units
  Future<bool> getIsMetricUnits();
  
  /// Sets the unit system preference
  /// [isMetric] - true for metric units, false for imperial units
  Future<void> setIsMetricUnits(bool isMetric);
}