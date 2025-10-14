// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_filter_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SessionFilterEntity {
  DateTime? get startDate => throw _privateConstructorUsedError;
  DateTime? get endDate => throw _privateConstructorUsedError;
  String? get sessionRating => throw _privateConstructorUsedError;
  String? get deviceId => throw _privateConstructorUsedError;
  String? get deviceName => throw _privateConstructorUsedError;
  SessionType get sessionType => throw _privateConstructorUsedError;

  /// Create a copy of SessionFilterEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SessionFilterEntityCopyWith<SessionFilterEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SessionFilterEntityCopyWith<$Res> {
  factory $SessionFilterEntityCopyWith(
          SessionFilterEntity value, $Res Function(SessionFilterEntity) then) =
      _$SessionFilterEntityCopyWithImpl<$Res, SessionFilterEntity>;
  @useResult
  $Res call(
      {DateTime? startDate,
      DateTime? endDate,
      String? sessionRating,
      String? deviceId,
      String? deviceName,
      SessionType sessionType});
}

/// @nodoc
class _$SessionFilterEntityCopyWithImpl<$Res, $Val extends SessionFilterEntity>
    implements $SessionFilterEntityCopyWith<$Res> {
  _$SessionFilterEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SessionFilterEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? sessionRating = freezed,
    Object? deviceId = freezed,
    Object? deviceName = freezed,
    Object? sessionType = null,
  }) {
    return _then(_value.copyWith(
      startDate: freezed == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      sessionRating: freezed == sessionRating
          ? _value.sessionRating
          : sessionRating // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceId: freezed == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceName: freezed == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String?,
      sessionType: null == sessionType
          ? _value.sessionType
          : sessionType // ignore: cast_nullable_to_non_nullable
              as SessionType,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SessionFilterEntityImplCopyWith<$Res>
    implements $SessionFilterEntityCopyWith<$Res> {
  factory _$$SessionFilterEntityImplCopyWith(_$SessionFilterEntityImpl value,
          $Res Function(_$SessionFilterEntityImpl) then) =
      __$$SessionFilterEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {DateTime? startDate,
      DateTime? endDate,
      String? sessionRating,
      String? deviceId,
      String? deviceName,
      SessionType sessionType});
}

/// @nodoc
class __$$SessionFilterEntityImplCopyWithImpl<$Res>
    extends _$SessionFilterEntityCopyWithImpl<$Res, _$SessionFilterEntityImpl>
    implements _$$SessionFilterEntityImplCopyWith<$Res> {
  __$$SessionFilterEntityImplCopyWithImpl(_$SessionFilterEntityImpl _value,
      $Res Function(_$SessionFilterEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of SessionFilterEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? startDate = freezed,
    Object? endDate = freezed,
    Object? sessionRating = freezed,
    Object? deviceId = freezed,
    Object? deviceName = freezed,
    Object? sessionType = null,
  }) {
    return _then(_$SessionFilterEntityImpl(
      startDate: freezed == startDate
          ? _value.startDate
          : startDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      endDate: freezed == endDate
          ? _value.endDate
          : endDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      sessionRating: freezed == sessionRating
          ? _value.sessionRating
          : sessionRating // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceId: freezed == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      deviceName: freezed == deviceName
          ? _value.deviceName
          : deviceName // ignore: cast_nullable_to_non_nullable
              as String?,
      sessionType: null == sessionType
          ? _value.sessionType
          : sessionType // ignore: cast_nullable_to_non_nullable
              as SessionType,
    ));
  }
}

/// @nodoc

class _$SessionFilterEntityImpl extends _SessionFilterEntity {
  const _$SessionFilterEntityImpl(
      {this.startDate,
      this.endDate,
      this.sessionRating,
      this.deviceId,
      this.deviceName,
      this.sessionType = SessionType.all})
      : super._();

  @override
  final DateTime? startDate;
  @override
  final DateTime? endDate;
  @override
  final String? sessionRating;
  @override
  final String? deviceId;
  @override
  final String? deviceName;
  @override
  @JsonKey()
  final SessionType sessionType;

  @override
  String toString() {
    return 'SessionFilterEntity(startDate: $startDate, endDate: $endDate, sessionRating: $sessionRating, deviceId: $deviceId, deviceName: $deviceName, sessionType: $sessionType)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SessionFilterEntityImpl &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.sessionRating, sessionRating) ||
                other.sessionRating == sessionRating) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.sessionType, sessionType) ||
                other.sessionType == sessionType));
  }

  @override
  int get hashCode => Object.hash(runtimeType, startDate, endDate,
      sessionRating, deviceId, deviceName, sessionType);

  /// Create a copy of SessionFilterEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SessionFilterEntityImplCopyWith<_$SessionFilterEntityImpl> get copyWith =>
      __$$SessionFilterEntityImplCopyWithImpl<_$SessionFilterEntityImpl>(
          this, _$identity);
}

abstract class _SessionFilterEntity extends SessionFilterEntity {
  const factory _SessionFilterEntity(
      {final DateTime? startDate,
      final DateTime? endDate,
      final String? sessionRating,
      final String? deviceId,
      final String? deviceName,
      final SessionType sessionType}) = _$SessionFilterEntityImpl;
  const _SessionFilterEntity._() : super._();

  @override
  DateTime? get startDate;
  @override
  DateTime? get endDate;
  @override
  String? get sessionRating;
  @override
  String? get deviceId;
  @override
  String? get deviceName;
  @override
  SessionType get sessionType;

  /// Create a copy of SessionFilterEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SessionFilterEntityImplCopyWith<_$SessionFilterEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
