// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_profile_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingProfileEntity {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  IconData get icon => throw _privateConstructorUsedError;
  int get order => throw _privateConstructorUsedError;
  TrainingProfileAction get action => throw _privateConstructorUsedError;

  /// Create a copy of TrainingProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingProfileEntityCopyWith<TrainingProfileEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingProfileEntityCopyWith<$Res> {
  factory $TrainingProfileEntityCopyWith(TrainingProfileEntity value,
          $Res Function(TrainingProfileEntity) then) =
      _$TrainingProfileEntityCopyWithImpl<$Res, TrainingProfileEntity>;
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      IconData icon,
      int order,
      TrainingProfileAction action});
}

/// @nodoc
class _$TrainingProfileEntityCopyWithImpl<$Res,
        $Val extends TrainingProfileEntity>
    implements $TrainingProfileEntityCopyWith<$Res> {
  _$TrainingProfileEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? icon = null,
    Object? order = null,
    Object? action = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as IconData,
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
      action: null == action
          ? _value.action
          : action // ignore: cast_nullable_to_non_nullable
              as TrainingProfileAction,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingProfileEntityImplCopyWith<$Res>
    implements $TrainingProfileEntityCopyWith<$Res> {
  factory _$$TrainingProfileEntityImplCopyWith(
          _$TrainingProfileEntityImpl value,
          $Res Function(_$TrainingProfileEntityImpl) then) =
      __$$TrainingProfileEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String description,
      IconData icon,
      int order,
      TrainingProfileAction action});
}

/// @nodoc
class __$$TrainingProfileEntityImplCopyWithImpl<$Res>
    extends _$TrainingProfileEntityCopyWithImpl<$Res,
        _$TrainingProfileEntityImpl>
    implements _$$TrainingProfileEntityImplCopyWith<$Res> {
  __$$TrainingProfileEntityImplCopyWithImpl(_$TrainingProfileEntityImpl _value,
      $Res Function(_$TrainingProfileEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? icon = null,
    Object? order = null,
    Object? action = null,
  }) {
    return _then(_$TrainingProfileEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      icon: null == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as IconData,
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
      action: null == action
          ? _value.action
          : action // ignore: cast_nullable_to_non_nullable
              as TrainingProfileAction,
    ));
  }
}

/// @nodoc

class _$TrainingProfileEntityImpl extends _TrainingProfileEntity {
  const _$TrainingProfileEntityImpl(
      {required this.id,
      required this.title,
      required this.description,
      required this.icon,
      required this.order,
      required this.action})
      : super._();

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final IconData icon;
  @override
  final int order;
  @override
  final TrainingProfileAction action;

  @override
  String toString() {
    return 'TrainingProfileEntity(id: $id, title: $title, description: $description, icon: $icon, order: $order, action: $action)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingProfileEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.order, order) || other.order == order) &&
            (identical(other.action, action) || other.action == action));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, id, title, description, icon, order, action);

  /// Create a copy of TrainingProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingProfileEntityImplCopyWith<_$TrainingProfileEntityImpl>
      get copyWith => __$$TrainingProfileEntityImplCopyWithImpl<
          _$TrainingProfileEntityImpl>(this, _$identity);
}

abstract class _TrainingProfileEntity extends TrainingProfileEntity {
  const factory _TrainingProfileEntity(
          {required final String id,
          required final String title,
          required final String description,
          required final IconData icon,
          required final int order,
          required final TrainingProfileAction action}) =
      _$TrainingProfileEntityImpl;
  const _TrainingProfileEntity._() : super._();

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  IconData get icon;
  @override
  int get order;
  @override
  TrainingProfileAction get action;

  /// Create a copy of TrainingProfileEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingProfileEntityImplCopyWith<_$TrainingProfileEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
