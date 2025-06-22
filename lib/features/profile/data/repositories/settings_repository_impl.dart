import '../../domain/repositories/settings_repository.dart';
import '../../../../core/services/settings_service.dart';

/// Implementation of SettingsRepository using SettingsService
class SettingsRepositoryImpl implements SettingsRepository {
  @override
  Future<bool> getIsMetricUnits() async {
    return await SettingsService.getIsMetricUnits();
  }

  @override
  Future<void> setIsMetricUnits(bool isMetric) async {
    await SettingsService.setIsMetricUnits(isMetric);
  }
}