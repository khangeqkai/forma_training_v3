import '../repositories/max_pull_session_repository.dart';
import '../entities/repetition_entity.dart';

/// Service to validate max pull data availability for training sessions
class MaxPullDataValidationService {
  final MaxPullSessionRepository _repository;

  MaxPullDataValidationService(this._repository);

  /// Check if max pull data exists for a specific device
  /// Returns true if at least one max pull session exists for the device
  Future<bool> hasMaxPullDataForDevice({
    required String userId,
    required String deviceId,
  }) async {
    final result = await _repository.getMaxPullSessionsByDevice(userId, deviceId);

    return result.fold(
      (failure) => false, // If error, assume no data
      (sessions) => sessions.isNotEmpty,
    );
  }

  /// Check if today's max pull data exists for a specific device
  /// Returns true if at least one max pull session exists for the device TODAY
  Future<bool> hasTodaysMaxPullForDevice({
    required String userId,
    required String deviceId,
  }) async {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final endOfToday = startOfToday.add(const Duration(days: 1));

    final result = await _repository.getMaxPullSessionsByDeviceAndDateRange(
      userId,
      deviceId,
      startOfToday,
      endOfToday,
    );

    return result.fold(
      (failure) => false, // If error, assume no data
      (sessions) => sessions.isNotEmpty,
    );
  }

  /// Validate max pull data based on target power mode and device
  /// Returns true if the required max pull data exists
  Future<bool> validateMaxPullDataForMode({
    required String userId,
    required String deviceId,
    required TargetPowerMode targetPowerMode,
  }) async {
    switch (targetPowerMode) {
      case TargetPowerMode.manual:
        // Manual mode doesn't need max pull data
        return true;

      case TargetPowerMode.percentMaxPull:
        // Requires any max pull session for the device
        return await hasMaxPullDataForDevice(
          userId: userId,
          deviceId: deviceId,
        );

      case TargetPowerMode.percentTodaysMaxPull:
        // Requires today's max pull session for the device
        return await hasTodaysMaxPullForDevice(
          userId: userId,
          deviceId: deviceId,
        );
    }
  }
}
