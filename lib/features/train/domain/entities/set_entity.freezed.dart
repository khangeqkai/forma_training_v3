// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'set_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SetEntity _$SetEntityFromJson(Map<String, dynamic> json) {
  return _SetEntity.fromJson(json);
}

/// @nodoc
mixin _$SetEntity {
  String get id => throw _privateConstructorUsedError;
  String? get name =>
      throw _privateConstructorUsedError; // null means auto-generated (Set 1, Set 2, etc.)
  List<RepetitionEntity> get repetitions => throw _privateConstructorUsedError;
  int get orderIndex => throw _privateConstructorUsedError;

  /// Serializes this SetEntity to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SetEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SetEntityCopyWith<SetEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SetEntityCopyWith<$Res> {
  factory $SetEntityCopyWith(SetEntity value, $Res Function(SetEntity) then) =
      _$SetEntityCopyWithImpl<$Res, SetEntity>;
  @useResult
  $Res call(
      {String id,
      String? name,
      List<RepetitionEntity> repetitions,
      int orderIndex});
}

/// @nodoc
class _$SetEntityCopyWithImpl<$Res, $Val extends SetEntity>
    implements $SetEntityCopyWith<$Res> {
  _$SetEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SetEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = freezed,
    Object? repetitions = null,
    Object? orderIndex = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      repetitions: null == repetitions
          ? _value.repetitions
          : repetitions // ignore: cast_nullable_to_non_nullable
              as List<RepetitionEntity>,
      orderIndex: null == orderIndex
          ? _value.orderIndex
          : orderIndex // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SetEntityImplCopyWith<$Res>
    implements $SetEntityCopyWith<$Res> {
  factory _$$SetEntityImplCopyWith(
          _$SetEntityImpl value, $Res Function(_$SetEntityImpl) then) =
      __$$SetEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String? name,
      List<RepetitionEntity> repetitions,
      int orderIndex});
}

/// @nodoc
class __$$SetEntityImplCopyWithImpl<$Res>
    extends _$SetEntityCopyWithImpl<$Res, _$SetEntityImpl>
    implements _$$SetEntityImplCopyWith<$Res> {
  __$$SetEntityImplCopyWithImpl(
      _$SetEntityImpl _value, $Res Function(_$SetEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of SetEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = freezed,
    Object? repetitions = null,
    Object? orderIndex = null,
  }) {
    return _then(_$SetEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      repetitions: null == repetitions
          ? _value._repetitions
          : repetitions // ignore: cast_nullable_to_non_nullable
              as List<RepetitionEntity>,
      orderIndex: null == orderIndex
          ? _value.orderIndex
          : orderIndex // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SetEntityImpl extends _SetEntity {
  const _$SetEntityImpl(
      {required this.id,
      this.name,
      required final List<RepetitionEntity> repetitions,
      required this.orderIndex})
      : _repetitions = repetitions,
        super._();

  factory _$SetEntityImpl.fromJson(Map<String, dynamic> json) =>
      _$$SetEntityImplFromJson(json);

  @override
  final String id;
  @override
  final String? name;
// null means auto-generated (Set 1, Set 2, etc.)
  final List<RepetitionEntity> _repetitions;
// null means auto-generated (Set 1, Set 2, etc.)
  @override
  List<RepetitionEntity> get repetitions {
    if (_repetitions is EqualUnmodifiableListView) return _repetitions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_repetitions);
  }

  @override
  final int orderIndex;

  @override
  String toString() {
    return 'SetEntity(id: $id, name: $name, repetitions: $repetitions, orderIndex: $orderIndex)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SetEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            const DeepCollectionEquality()
                .equals(other._repetitions, _repetitions) &&
            (identical(other.orderIndex, orderIndex) ||
                other.orderIndex == orderIndex));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name,
      const DeepCollectionEquality().hash(_repetitions), orderIndex);

  /// Create a copy of SetEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SetEntityImplCopyWith<_$SetEntityImpl> get copyWith =>
      __$$SetEntityImplCopyWithImpl<_$SetEntityImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SetEntityImplToJson(
      this,
    );
  }
}

abstract class _SetEntity extends SetEntity {
  const factory _SetEntity(
      {required final String id,
      final String? name,
      required final List<RepetitionEntity> repetitions,
      required final int orderIndex}) = _$SetEntityImpl;
  const _SetEntity._() : super._();

  factory _SetEntity.fromJson(Map<String, dynamic> json) =
      _$SetEntityImpl.fromJson;

  @override
  String get id;
  @override
  String? get name; // null means auto-generated (Set 1, Set 2, etc.)
  @override
  List<RepetitionEntity> get repetitions;
  @override
  int get orderIndex;

  /// Create a copy of SetEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SetEntityImplCopyWith<_$SetEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
