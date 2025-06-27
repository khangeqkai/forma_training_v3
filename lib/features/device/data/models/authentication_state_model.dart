import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/authentication_state_entity.dart';

part 'authentication_state_model.freezed.dart';
part 'authentication_state_model.g.dart';

@freezed
class AuthenticationStateModel with _$AuthenticationStateModel {
  const factory AuthenticationStateModel({
    required String deviceId,
    required int authStateValue,
    required String startTime,
    String? completionTime,
    String? error,
    @Default(false) bool isInProgress,
    @Default(false) bool hasAppAuthenticated,
    @Default(false) bool hasDeviceAuthenticated,
    @Default(0) int phase1Attempts,
    @Default(0) int phase2Attempts,
    String? lastAttemptTime,
  }) = _AuthenticationStateModel;

  factory AuthenticationStateModel.fromJson(Map<String, dynamic> json) =>
      _$AuthenticationStateModelFromJson(json);
}

/// Extension for converting between model and entity
extension AuthenticationStateModelExt on AuthenticationStateModel {
  AuthenticationStateEntity toEntity() {
    return AuthenticationStateEntity(
      deviceId: deviceId,
      authState: AuthState.fromValue(authStateValue),
      startTime: DateTime.parse(startTime),
      completionTime: completionTime != null ? DateTime.parse(completionTime!) : null,
      error: error,
      isInProgress: isInProgress,
      hasAppAuthenticated: hasAppAuthenticated,
      hasDeviceAuthenticated: hasDeviceAuthenticated,
      phase1Attempts: phase1Attempts,
      phase2Attempts: phase2Attempts,
      lastAttemptTime: lastAttemptTime != null ? DateTime.parse(lastAttemptTime!) : null,
    );
  }
}

extension AuthenticationStateEntityExt on AuthenticationStateEntity {
  AuthenticationStateModel toModel() {
    return AuthenticationStateModel(
      deviceId: deviceId,
      authStateValue: authState.value,
      startTime: startTime.toIso8601String(),
      completionTime: completionTime?.toIso8601String(),
      error: error,
      isInProgress: isInProgress,
      hasAppAuthenticated: hasAppAuthenticated,
      hasDeviceAuthenticated: hasDeviceAuthenticated,
      phase1Attempts: phase1Attempts,
      phase2Attempts: phase2Attempts,
      lastAttemptTime: lastAttemptTime?.toIso8601String(),
    );
  }
}