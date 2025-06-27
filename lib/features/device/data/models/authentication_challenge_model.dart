import 'package:freezed_annotation/freezed_annotation.dart';
import 'dart:typed_data';
import 'dart:convert';
import '../../domain/entities/authentication_challenge_entity.dart';

part 'authentication_challenge_model.freezed.dart';
part 'authentication_challenge_model.g.dart';

@freezed
class AuthenticationChallengeModel with _$AuthenticationChallengeModel {
  const factory AuthenticationChallengeModel({
    required String deviceId,
    required String type, // 'deviceToApp' or 'appToDevice'
    required String challenge, // Base64 encoded
    required String timestamp,
    String? response, // Base64 encoded
    String? deviceIdBytes, // Base64 encoded
    @Default(false) bool isValid,
    @Default(false) bool isProcessed,
    String? error,
  }) = _AuthenticationChallengeModel;

  factory AuthenticationChallengeModel.fromJson(Map<String, dynamic> json) =>
      _$AuthenticationChallengeModelFromJson(json);
}

/// Extension for converting between model and entity
extension AuthenticationChallengeModelExt on AuthenticationChallengeModel {
  AuthenticationChallengeEntity toEntity() {
    return AuthenticationChallengeEntity(
      deviceId: deviceId,
      type: _parseChallengeType(type),
      challenge: Uint8List.fromList(base64Decode(challenge)),
      timestamp: DateTime.parse(timestamp),
      response: response != null ? Uint8List.fromList(base64Decode(response!)) : null,
      deviceIdBytes: deviceIdBytes != null ? Uint8List.fromList(base64Decode(deviceIdBytes!)) : null,
      isValid: isValid,
      isProcessed: isProcessed,
      error: error,
    );
  }
  
  ChallengeType _parseChallengeType(String typeString) {
    switch (typeString) {
      case 'deviceToApp':
        return ChallengeType.deviceToApp;
      case 'appToDevice':
        return ChallengeType.appToDevice;
      default:
        return ChallengeType.deviceToApp;
    }
  }
}

extension AuthenticationChallengeEntityExt on AuthenticationChallengeEntity {
  AuthenticationChallengeModel toModel() {
    return AuthenticationChallengeModel(
      deviceId: deviceId,
      type: _challengeTypeToString(type),
      challenge: base64Encode(challenge),
      timestamp: timestamp.toIso8601String(),
      response: response != null ? base64Encode(response!) : null,
      deviceIdBytes: deviceIdBytes != null ? base64Encode(deviceIdBytes!) : null,
      isValid: isValid,
      isProcessed: isProcessed,
      error: error,
    );
  }
  
  String _challengeTypeToString(ChallengeType challengeType) {
    switch (challengeType) {
      case ChallengeType.deviceToApp:
        return 'deviceToApp';
      case ChallengeType.appToDevice:
        return 'appToDevice';
    }
  }
}