import '../repositories/max_pull_chart_repository.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';

class GetUserTrainingDevicesUseCase {
  final MaxPullChartRepository _repository;

  GetUserTrainingDevicesUseCase(this._repository);

  Future<List<TrainingDeviceEntity>> execute(String userId) async {
    final devices = await _repository.getUserTrainingDevices(userId);

    // Add standard device if not already in list
    final hasStandardDevice = devices.any((d) => d.id == TrainingDeviceEntity.standardDevice.id);
    if (!hasStandardDevice) {
      return [TrainingDeviceEntity.standardDevice, ...devices];
    }

    return devices;
  }
}