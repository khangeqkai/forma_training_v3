// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'repetition_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RepetitionEntity _$RepetitionEntityFromJson(Map<String, dynamic> json) {
  return _RepetitionEntity.fromJson(json);
}

/// @nodoc
mixin _$RepetitionEntity {
  String get id => throw _privateConstructorUsedError;
  RepetitionType get type => throw _privateConstructorUsedError;
  int get durationSeconds => throw _privateConstructorUsedError;
  double? get targetLoad => throw _privateConstructorUsedError;

  /// Serializes this RepetitionEntity to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RepetitionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RepetitionEntityCopyWith<RepetitionEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RepetitionEntityCopyWith<$Res> {
  factory $RepetitionEntityCopyWith(
          RepetitionEntity value, $Res Function(RepetitionEntity) then) =
      _$RepetitionEntityCopyWithImpl<$Res, RepetitionEntity>;
  @useResult
  $Res call(
      {String id,
      RepetitionType type,
      int durationSeconds,
      double? targetLoad});
}

/// @nodoc
class _$RepetitionEntityCopyWithImpl<$Res, $Val extends RepetitionEntity>
    implements $RepetitionEntityCopyWith<$Res> {
  _$RepetitionEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RepetitionEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? durationSeconds = null,
    Object? targetLoad = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as RepetitionType,
      durationSeconds: null == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      targetLoad: freezed == targetLoad
          ? _value.targetLoad
          : targetLoad // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RepetitionEntityImplCopyWith<$Res>
    implements $RepetitionEntityCopyWith<$Res> {
  factory _$$RepetitionEntityImplCopyWith(_$RepetitionEntityImpl value,
          $Res Function(_$RepetitionEntityImpl) then) =
      __$$RepetitionEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      RepetitionType type,
      int durationSeconds,
      double? targetLoad});
}

/// @nodoc
class __$$RepetitionEntityImplCopyWithImpl<$Res>
    extends _$RepetitionEntityCopyWithImpl<$Res, _$RepetitionEntityImpl>
    implements _$$RepetitionEntityImplCopyWith<$Res> {
  __$$RepetitionEntityImplCopyWithImpl(_$RepetitionEntityImpl _value,
      $Res Function(_$RepetitionEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of RepetitionEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? durationSeconds = null,
    Object? targetLoad = freezed,
  }) {
    return _then(_$RepetitionEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as RepetitionType,
      durationSeconds: null == durationSeconds
          ? _value.durationSeconds
          : durationSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      targetLoad: freezed == targetLoad
          ? _value.targetLoad
          : targetLoad // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RepetitionEntityImpl implements _RepetitionEntity {
  const _$RepetitionEntityImpl(
      {required this.id,
      required this.type,
      required this.durationSeconds,
      this.targetLoad});

  factory _$RepetitionEntityImpl.fromJson(Map<String, dynamic> json) =>
      _$$RepetitionEntityImplFromJson(json);

  @override
  final String id;
  @override
  final RepetitionType type;
  @override
  final int durationSeconds;
  @override
  final double? targetLoad;

  @override
  String toString() {
    return 'RepetitionEntity(id: $id, type: $type, durationSeconds: $durationSeconds, targetLoad: $targetLoad)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RepetitionEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.targetLoad, targetLoad) ||
                other.targetLoad == targetLoad));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, type, durationSeconds, targetLoad);

  /// Create a copy of RepetitionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RepetitionEntityImplCopyWith<_$RepetitionEntityImpl> get copyWith =>
      __$$RepetitionEntityImplCopyWithImpl<_$RepetitionEntityImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RepetitionEntityImplToJson(
      this,
    );
  }
}

abstract class _RepetitionEntity implements RepetitionEntity {
  const factory _RepetitionEntity(
      {required final String id,
      required final RepetitionType type,
      required final int durationSeconds,
      final double? targetLoad}) = _$RepetitionEntityImpl;

  factory _RepetitionEntity.fromJson(Map<String, dynamic> json) =
      _$RepetitionEntityImpl.fromJson;

  @override
  String get id;
  @override
  RepetitionType get type;
  @override
  int get durationSeconds;
  @override
  double? get targetLoad;

  /// Create a copy of RepetitionEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RepetitionEntityImplCopyWith<_$RepetitionEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
