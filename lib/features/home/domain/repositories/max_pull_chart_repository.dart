import '../entities/max_pull_chart_data_entity.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';

abstract class MaxPullChartRepository {
  Future<MaxPullChartDataEntity> getMaxPullChartData({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> deviceIds,
  });

  Future<List<TrainingDeviceEntity>> getUserTrainingDevices(String userId);
}