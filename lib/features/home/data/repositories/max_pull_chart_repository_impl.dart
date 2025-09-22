import '../../domain/repositories/max_pull_chart_repository.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../datasources/max_pull_chart_remote_datasource.dart';

class MaxPullChartRepositoryImpl implements MaxPullChartRepository {
  final MaxPullChartRemoteDatasource _remoteDatasource;

  MaxPullChartRepositoryImpl(this._remoteDatasource);

  @override
  Future<MaxPullChartDataEntity> getMaxPullChartData({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
    required List<String> deviceIds,
  }) async {
    try {
      return await _remoteDatasource.getMaxPullChartData(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
        deviceIds: deviceIds,
      );
    } catch (e) {
      throw Exception('Failed to load max pull chart data: $e');
    }
  }

  @override
  Future<List<TrainingDeviceEntity>> getUserTrainingDevices(String userId) async {
    try {
      return await _remoteDatasource.getUserTrainingDevices(userId);
    } catch (e) {
      throw Exception('Failed to load training devices: $e');
    }
  }
}