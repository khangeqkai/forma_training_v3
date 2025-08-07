import 'package:freezed_annotation/freezed_annotation.dart';
import 'firmware_entity.dart';

part 'ota_session_entity.freezed.dart';

@freezed
class OtaSessionEntity with _$OtaSessionEntity {
  const factory OtaSessionEntity({
    required String id,
    required String deviceId,
    required FirmwareEntity firmware,
    required OtaSessionState state,
    required DateTime startedAt,
    @Default(0) int progressPercentage,
    @Default(0) int bytesTransferred,
    @Default(0) int totalBytes,
    DateTime? completedAt,
    String? errorMessage,
    String? errorCode,
    @Default(0) double transferRate, // bytes per second
    Duration? estimatedTimeRemaining,
    String? currentPhase,
  }) = _OtaSessionEntity;

  const OtaSessionEntity._();

  /// Get formatted transfer rate
  String get transferRateFormatted {
    if (transferRate < 1024) {
      return '${transferRate.toStringAsFixed(0)} B/s';
    } else if (transferRate < 1024 * 1024) {
      return '${(transferRate / 1024).toStringAsFixed(1)} KB/s';
    } else {
      return '${(transferRate / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    }
  }

  /// Get formatted bytes transferred
  String get bytesTransferredFormatted {
    if (bytesTransferred < 1024) {
      return '$bytesTransferred B';
    } else if (bytesTransferred < 1024 * 1024) {
      return '${(bytesTransferred / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytesTransferred / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// Get session duration
  Duration get duration {
    final endTime = completedAt ?? DateTime.now();
    return endTime.difference(startedAt);
  }

  /// Check if session is active (in progress)
  bool get isActive {
    return state.when(
      initialized: () => false,
      downloading: () => true,
      transferring: () => true,
      verifying: () => true,
      completed: () => false,
      failed: () => false,
      aborted: () => false,
    );
  }

  /// Check if session completed successfully
  bool get isCompleted {
    return state.when(
      initialized: () => false,
      downloading: () => false,
      transferring: () => false,
      verifying: () => false,
      completed: () => true,
      failed: () => false,
      aborted: () => false,
    );
  }

  /// Check if session failed
  bool get isFailed {
    return state.when(
      initialized: () => false,
      downloading: () => false,
      transferring: () => false,
      verifying: () => false,
      completed: () => false,
      failed: () => true,
      aborted: () => false,
    );
  }

  /// Check if session was aborted
  bool get isAborted {
    return state.when(
      initialized: () => false,
      downloading: () => false,
      transferring: () => false,
      verifying: () => false,
      completed: () => false,
      failed: () => false,
      aborted: () => true,
    );
  }

  /// Get estimated time remaining formatted
  String get estimatedTimeRemainingFormatted {
    if (estimatedTimeRemaining == null) return 'Unknown';
    
    final remaining = estimatedTimeRemaining!;
    if (remaining.inMinutes < 1) {
      return '${remaining.inSeconds}s';
    } else if (remaining.inHours < 1) {
      return '${remaining.inMinutes}m ${remaining.inSeconds % 60}s';
    } else {
      return '${remaining.inHours}h ${remaining.inMinutes % 60}m';
    }
  }
}

@freezed
class OtaSessionState with _$OtaSessionState {
  const factory OtaSessionState.initialized() = _Initialized;
  const factory OtaSessionState.downloading() = _Downloading;
  const factory OtaSessionState.transferring() = _Transferring;
  const factory OtaSessionState.verifying() = _Verifying;
  const factory OtaSessionState.completed() = _Completed;
  const factory OtaSessionState.failed() = _Failed;
  const factory OtaSessionState.aborted() = _Aborted;

  const OtaSessionState._();

  String get displayName {
    return when(
      initialized: () => 'Initializing',
      downloading: () => 'Downloading firmware',
      transferring: () => 'Transferring to device',
      verifying: () => 'Verifying firmware',
      completed: () => 'Completed',
      failed: () => 'Failed',
      aborted: () => 'Aborted',
    );
  }

  bool get isTerminal {
    return when(
      initialized: () => false,
      downloading: () => false,
      transferring: () => false,
      verifying: () => false,
      completed: () => true,
      failed: () => true,
      aborted: () => true,
    );
  }
}