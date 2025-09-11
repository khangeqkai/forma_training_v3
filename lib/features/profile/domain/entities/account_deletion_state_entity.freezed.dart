// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'account_deletion_state_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AccountDeletionStateEntity {
  bool get isLoading => throw _privateConstructorUsedError;
  String get confirmationText => throw _privateConstructorUsedError;
  bool get isConfirmationValid => throw _privateConstructorUsedError;
  bool get showFirstDialog => throw _privateConstructorUsedError;
  bool get showSecondDialog => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  /// Create a copy of AccountDeletionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AccountDeletionStateEntityCopyWith<AccountDeletionStateEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AccountDeletionStateEntityCopyWith<$Res> {
  factory $AccountDeletionStateEntityCopyWith(AccountDeletionStateEntity value,
          $Res Function(AccountDeletionStateEntity) then) =
      _$AccountDeletionStateEntityCopyWithImpl<$Res,
          AccountDeletionStateEntity>;
  @useResult
  $Res call(
      {bool isLoading,
      String confirmationText,
      bool isConfirmationValid,
      bool showFirstDialog,
      bool showSecondDialog,
      String? error});
}

/// @nodoc
class _$AccountDeletionStateEntityCopyWithImpl<$Res,
        $Val extends AccountDeletionStateEntity>
    implements $AccountDeletionStateEntityCopyWith<$Res> {
  _$AccountDeletionStateEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AccountDeletionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? confirmationText = null,
    Object? isConfirmationValid = null,
    Object? showFirstDialog = null,
    Object? showSecondDialog = null,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      confirmationText: null == confirmationText
          ? _value.confirmationText
          : confirmationText // ignore: cast_nullable_to_non_nullable
              as String,
      isConfirmationValid: null == isConfirmationValid
          ? _value.isConfirmationValid
          : isConfirmationValid // ignore: cast_nullable_to_non_nullable
              as bool,
      showFirstDialog: null == showFirstDialog
          ? _value.showFirstDialog
          : showFirstDialog // ignore: cast_nullable_to_non_nullable
              as bool,
      showSecondDialog: null == showSecondDialog
          ? _value.showSecondDialog
          : showSecondDialog // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AccountDeletionStateEntityImplCopyWith<$Res>
    implements $AccountDeletionStateEntityCopyWith<$Res> {
  factory _$$AccountDeletionStateEntityImplCopyWith(
          _$AccountDeletionStateEntityImpl value,
          $Res Function(_$AccountDeletionStateEntityImpl) then) =
      __$$AccountDeletionStateEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      String confirmationText,
      bool isConfirmationValid,
      bool showFirstDialog,
      bool showSecondDialog,
      String? error});
}

/// @nodoc
class __$$AccountDeletionStateEntityImplCopyWithImpl<$Res>
    extends _$AccountDeletionStateEntityCopyWithImpl<$Res,
        _$AccountDeletionStateEntityImpl>
    implements _$$AccountDeletionStateEntityImplCopyWith<$Res> {
  __$$AccountDeletionStateEntityImplCopyWithImpl(
      _$AccountDeletionStateEntityImpl _value,
      $Res Function(_$AccountDeletionStateEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of AccountDeletionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? confirmationText = null,
    Object? isConfirmationValid = null,
    Object? showFirstDialog = null,
    Object? showSecondDialog = null,
    Object? error = freezed,
  }) {
    return _then(_$AccountDeletionStateEntityImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      confirmationText: null == confirmationText
          ? _value.confirmationText
          : confirmationText // ignore: cast_nullable_to_non_nullable
              as String,
      isConfirmationValid: null == isConfirmationValid
          ? _value.isConfirmationValid
          : isConfirmationValid // ignore: cast_nullable_to_non_nullable
              as bool,
      showFirstDialog: null == showFirstDialog
          ? _value.showFirstDialog
          : showFirstDialog // ignore: cast_nullable_to_non_nullable
              as bool,
      showSecondDialog: null == showSecondDialog
          ? _value.showSecondDialog
          : showSecondDialog // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$AccountDeletionStateEntityImpl extends _AccountDeletionStateEntity {
  const _$AccountDeletionStateEntityImpl(
      {this.isLoading = false,
      this.confirmationText = '',
      this.isConfirmationValid = false,
      this.showFirstDialog = false,
      this.showSecondDialog = false,
      this.error})
      : super._();

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final String confirmationText;
  @override
  @JsonKey()
  final bool isConfirmationValid;
  @override
  @JsonKey()
  final bool showFirstDialog;
  @override
  @JsonKey()
  final bool showSecondDialog;
  @override
  final String? error;

  @override
  String toString() {
    return 'AccountDeletionStateEntity(isLoading: $isLoading, confirmationText: $confirmationText, isConfirmationValid: $isConfirmationValid, showFirstDialog: $showFirstDialog, showSecondDialog: $showSecondDialog, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AccountDeletionStateEntityImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.confirmationText, confirmationText) ||
                other.confirmationText == confirmationText) &&
            (identical(other.isConfirmationValid, isConfirmationValid) ||
                other.isConfirmationValid == isConfirmationValid) &&
            (identical(other.showFirstDialog, showFirstDialog) ||
                other.showFirstDialog == showFirstDialog) &&
            (identical(other.showSecondDialog, showSecondDialog) ||
                other.showSecondDialog == showSecondDialog) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoading, confirmationText,
      isConfirmationValid, showFirstDialog, showSecondDialog, error);

  /// Create a copy of AccountDeletionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AccountDeletionStateEntityImplCopyWith<_$AccountDeletionStateEntityImpl>
      get copyWith => __$$AccountDeletionStateEntityImplCopyWithImpl<
          _$AccountDeletionStateEntityImpl>(this, _$identity);
}

abstract class _AccountDeletionStateEntity extends AccountDeletionStateEntity {
  const factory _AccountDeletionStateEntity(
      {final bool isLoading,
      final String confirmationText,
      final bool isConfirmationValid,
      final bool showFirstDialog,
      final bool showSecondDialog,
      final String? error}) = _$AccountDeletionStateEntityImpl;
  const _AccountDeletionStateEntity._() : super._();

  @override
  bool get isLoading;
  @override
  String get confirmationText;
  @override
  bool get isConfirmationValid;
  @override
  bool get showFirstDialog;
  @override
  bool get showSecondDialog;
  @override
  String? get error;

  /// Create a copy of AccountDeletionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AccountDeletionStateEntityImplCopyWith<_$AccountDeletionStateEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
