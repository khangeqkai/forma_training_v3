import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/user_entity.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String email,
    String? phone,
    String? emailConfirmedAt,
    String? lastSignInAt,
  }) = _UserModel;
  
  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}

extension UserModelX on UserModel {
  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    phone: phone,
    emailConfirmedAt: emailConfirmedAt != null ? DateTime.tryParse(emailConfirmedAt!) : null,
    lastSignInAt: lastSignInAt != null ? DateTime.tryParse(lastSignInAt!) : null,
  );
}