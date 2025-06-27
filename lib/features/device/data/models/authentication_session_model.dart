import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:typed_data';
import 'dart:convert';
import '../../domain/entities/authentication_session_entity.dart';

part 'authentication_session_model.freezed.dart';
part 'authentication_session_model.g.dart';

@freezed
class AuthenticationSessionModel with _$AuthenticationSessionModel {
  const factory AuthenticationSessionModel({
    required String deviceId,
    required String sessionId,
    required String startTime,
    String? lastActivityTime,
    required String deviceIdBytes, // Base64 encoded
    String? deviceChallenge, // Base64 encoded
    String? appChallenge, // Base64 encoded
    String? appResponse, // Base64 encoded
    String? deviceResponse, // Base64 encoded
    @Default(false) bool isActive,
    @Default(false) bool isExpired,
    String? deviceName,
    String? deviceMacAddress,
  }) = _AuthenticationSessionModel;

  factory AuthenticationSessionModel.fromJson(Map<String, dynamic> json) =>
      _$AuthenticationSessionModelFromJson(json);
}

/// Extension for converting between model and entity
extension AuthenticationSessionModelExt on AuthenticationSessionModel {
  AuthenticationSessionEntity toEntity() {
    return AuthenticationSessionEntity(
      deviceId: deviceId,
      sessionId: sessionId,
      startTime: DateTime.parse(startTime),
      lastActivityTime: lastActivityTime != null ? DateTime.parse(lastActivityTime!) : null,
      deviceIdBytes: Uint8List.fromList(base64Decode(deviceIdBytes)),
      deviceChallenge: deviceChallenge != null ? Uint8List.fromList(base64Decode(deviceChallenge!)) : null,
      appChallenge: appChallenge != null ? Uint8List.fromList(base64Decode(appChallenge!)) : null,
      appResponse: appResponse != null ? Uint8List.fromList(base64Decode(appResponse!)) : null,
      deviceResponse: deviceResponse != null ? Uint8List.fromList(base64Decode(deviceResponse!)) : null,
      isActive: isActive,
      isExpired: isExpired,
      deviceName: deviceName,
      deviceMacAddress: deviceMacAddress,
    );
  }
}

extension AuthenticationSessionEntityExt on AuthenticationSessionEntity {
  AuthenticationSessionModel toModel() {
    return AuthenticationSessionModel(
      deviceId: deviceId,
      sessionId: sessionId,
      startTime: startTime.toIso8601String(),
      lastActivityTime: lastActivityTime?.toIso8601String(),
      deviceIdBytes: base64Encode(deviceIdBytes),
      deviceChallenge: deviceChallenge != null ? base64Encode(deviceChallenge!) : null,
      appChallenge: appChallenge != null ? base64Encode(appChallenge!) : null,
      appResponse: appResponse != null ? base64Encode(appResponse!) : null,
      deviceResponse: deviceResponse != null ? base64Encode(deviceResponse!) : null,
      isActive: isActive,
      isExpired: isExpired,
      deviceName: deviceName,
      deviceMacAddress: deviceMacAddress,
    );
  }
}