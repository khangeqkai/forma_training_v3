import '../../domain/repositories/settings_repository.dart';
import '../../../../core/services/settings_service.dart';

/// Implementation of SettingsRepository using SettingsService
class SettingsRepositoryImpl implements SettingsRepository {
  @override
  Future<bool> getIsMetricUnits() async {
    // Logging handled by SettingsService layer
    return await SettingsService.getIsMetricUnits();
  }

  @override
  Future<void> setIsMetricUnits(bool isMetric) async {
    // Logging handled by SettingsService layer
    await SettingsService.setIsMetricUnits(isMetric);
  }
}