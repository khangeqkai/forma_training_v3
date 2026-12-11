import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:powersync/sqlite3_common.dart' as sqlite;
import '../../../../core/utils/color_hex.dart';
import '../../domain/entities/training_device_entity.dart';
import '../../../../core/utils/stored_time.dart';

part 'training_device_model.freezed.dart';
part 'training_device_model.g.dart';

@freezed
class TrainingDeviceModel with _$TrainingDeviceModel {
  const factory TrainingDeviceModel({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    @JsonKey(name: 'size_mm') required double sizeMm,
    required String nickname,
    @JsonKey(name: 'color_hex') required String colorHex,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _TrainingDeviceModel;

  factory TrainingDeviceModel.fromJson(Map<String, dynamic> json) =>
      _$TrainingDeviceModelFromJson(json);
}

extension TrainingDeviceModelX on TrainingDeviceModel {
  TrainingDeviceEntity toEntity() => TrainingDeviceEntity(
        id: id,
        userId: userId,
        sizeMm: sizeMm,
        nickname: nickname,
        color: ColorHex.parse(colorHex),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  static TrainingDeviceModel fromEntity(TrainingDeviceEntity entity) =>
      TrainingDeviceModel(
        id: entity.id,
        userId: entity.userId,
        sizeMm: entity.sizeMm,
        nickname: entity.nickname,
        colorHex: entity.colorHex,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  static TrainingDeviceModel fromRow(sqlite.Row row) {
    T column<T>(String key) {
      final value = row[key];
      if (value is! T) {
        throw FormatException(
            'training_devices row ${row['id']}: column "$key" is $value, '
            'expected $T');
      }
      return value;
    }

    return TrainingDeviceModel(
      id: column<String>('id'),
      userId: column<String>('user_id'),
      sizeMm: column<num>('size_mm').toDouble(),
      nickname: column<String>('nickname'),
      colorHex: column<String>('color_hex'),
      createdAt: StoredTime.parseUtcInstant(column<String>('created_at')),
      updatedAt: StoredTime.parseUtcInstant(column<String>('updated_at')),
    );
  }
}
