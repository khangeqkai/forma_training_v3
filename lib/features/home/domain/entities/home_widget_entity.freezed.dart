// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_widget_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$HomeWidgetEntity {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  int get order => throw _privateConstructorUsedError;

  /// Create a copy of HomeWidgetEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $HomeWidgetEntityCopyWith<HomeWidgetEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HomeWidgetEntityCopyWith<$Res> {
  factory $HomeWidgetEntityCopyWith(
          HomeWidgetEntity value, $Res Function(HomeWidgetEntity) then) =
      _$HomeWidgetEntityCopyWithImpl<$Res, HomeWidgetEntity>;
  @useResult
  $Res call({String id, String title, int order});
}

/// @nodoc
class _$HomeWidgetEntityCopyWithImpl<$Res, $Val extends HomeWidgetEntity>
    implements $HomeWidgetEntityCopyWith<$Res> {
  _$HomeWidgetEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of HomeWidgetEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? order = null,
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
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$HomeWidgetEntityImplCopyWith<$Res>
    implements $HomeWidgetEntityCopyWith<$Res> {
  factory _$$HomeWidgetEntityImplCopyWith(_$HomeWidgetEntityImpl value,
          $Res Function(_$HomeWidgetEntityImpl) then) =
      __$$HomeWidgetEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String title, int order});
}

/// @nodoc
class __$$HomeWidgetEntityImplCopyWithImpl<$Res>
    extends _$HomeWidgetEntityCopyWithImpl<$Res, _$HomeWidgetEntityImpl>
    implements _$$HomeWidgetEntityImplCopyWith<$Res> {
  __$$HomeWidgetEntityImplCopyWithImpl(_$HomeWidgetEntityImpl _value,
      $Res Function(_$HomeWidgetEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of HomeWidgetEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? order = null,
  }) {
    return _then(_$HomeWidgetEntityImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      order: null == order
          ? _value.order
          : order // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$HomeWidgetEntityImpl extends _HomeWidgetEntity {
  const _$HomeWidgetEntityImpl(
      {required this.id, required this.title, required this.order})
      : super._();

  @override
  final String id;
  @override
  final String title;
  @override
  final int order;

  @override
  String toString() {
    return 'HomeWidgetEntity(id: $id, title: $title, order: $order)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$HomeWidgetEntityImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.order, order) || other.order == order));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, title, order);

  /// Create a copy of HomeWidgetEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$HomeWidgetEntityImplCopyWith<_$HomeWidgetEntityImpl> get copyWith =>
      __$$HomeWidgetEntityImplCopyWithImpl<_$HomeWidgetEntityImpl>(
          this, _$identity);
}

abstract class _HomeWidgetEntity extends HomeWidgetEntity {
  const factory _HomeWidgetEntity(
      {required final String id,
      required final String title,
      required final int order}) = _$HomeWidgetEntityImpl;
  const _HomeWidgetEntity._() : super._();

  @override
  String get id;
  @override
  String get title;
  @override
  int get order;

  /// Create a copy of HomeWidgetEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$HomeWidgetEntityImplCopyWith<_$HomeWidgetEntityImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
