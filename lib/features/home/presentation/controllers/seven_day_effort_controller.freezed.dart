// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'seven_day_effort_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$SevenDayEffortState {
  SevenDayEffortStatsEntity? get stats => throw _privateConstructorUsedError;
  DateTime? get selectedDate => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;

  /// Create a copy of SevenDayEffortState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SevenDayEffortStateCopyWith<SevenDayEffortState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SevenDayEffortStateCopyWith<$Res> {
  factory $SevenDayEffortStateCopyWith(
          SevenDayEffortState value, $Res Function(SevenDayEffortState) then) =
      _$SevenDayEffortStateCopyWithImpl<$Res, SevenDayEffortState>;
  @useResult
  $Res call(
      {SevenDayEffortStatsEntity? stats,
      DateTime? selectedDate,
      bool isLoading,
      String? errorMessage});

  $SevenDayEffortStatsEntityCopyWith<$Res>? get stats;
}

/// @nodoc
class _$SevenDayEffortStateCopyWithImpl<$Res, $Val extends SevenDayEffortState>
    implements $SevenDayEffortStateCopyWith<$Res> {
  _$SevenDayEffortStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SevenDayEffortState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? stats = freezed,
    Object? selectedDate = freezed,
    Object? isLoading = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_value.copyWith(
      stats: freezed == stats
          ? _value.stats
          : stats // ignore: cast_nullable_to_non_nullable
              as SevenDayEffortStatsEntity?,
      selectedDate: freezed == selectedDate
          ? _value.selectedDate
          : selectedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of SevenDayEffortState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SevenDayEffortStatsEntityCopyWith<$Res>? get stats {
    if (_value.stats == null) {
      return null;
    }

    return $SevenDayEffortStatsEntityCopyWith<$Res>(_value.stats!, (value) {
      return _then(_value.copyWith(stats: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$SevenDayEffortStateImplCopyWith<$Res>
    implements $SevenDayEffortStateCopyWith<$Res> {
  factory _$$SevenDayEffortStateImplCopyWith(_$SevenDayEffortStateImpl value,
          $Res Function(_$SevenDayEffortStateImpl) then) =
      __$$SevenDayEffortStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {SevenDayEffortStatsEntity? stats,
      DateTime? selectedDate,
      bool isLoading,
      String? errorMessage});

  @override
  $SevenDayEffortStatsEntityCopyWith<$Res>? get stats;
}

/// @nodoc
class __$$SevenDayEffortStateImplCopyWithImpl<$Res>
    extends _$SevenDayEffortStateCopyWithImpl<$Res, _$SevenDayEffortStateImpl>
    implements _$$SevenDayEffortStateImplCopyWith<$Res> {
  __$$SevenDayEffortStateImplCopyWithImpl(_$SevenDayEffortStateImpl _value,
      $Res Function(_$SevenDayEffortStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of SevenDayEffortState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? stats = freezed,
    Object? selectedDate = freezed,
    Object? isLoading = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_$SevenDayEffortStateImpl(
      stats: freezed == stats
          ? _value.stats
          : stats // ignore: cast_nullable_to_non_nullable
              as SevenDayEffortStatsEntity?,
      selectedDate: freezed == selectedDate
          ? _value.selectedDate
          : selectedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$SevenDayEffortStateImpl extends _SevenDayEffortState {
  const _$SevenDayEffortStateImpl(
      {this.stats,
      this.selectedDate,
      this.isLoading = false,
      this.errorMessage})
      : super._();

  @override
  final SevenDayEffortStatsEntity? stats;
  @override
  final DateTime? selectedDate;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  final String? errorMessage;

  @override
  String toString() {
    return 'SevenDayEffortState(stats: $stats, selectedDate: $selectedDate, isLoading: $isLoading, errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SevenDayEffortStateImpl &&
            (identical(other.stats, stats) || other.stats == stats) &&
            (identical(other.selectedDate, selectedDate) ||
                other.selectedDate == selectedDate) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, stats, selectedDate, isLoading, errorMessage);

  /// Create a copy of SevenDayEffortState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SevenDayEffortStateImplCopyWith<_$SevenDayEffortStateImpl> get copyWith =>
      __$$SevenDayEffortStateImplCopyWithImpl<_$SevenDayEffortStateImpl>(
          this, _$identity);
}

abstract class _SevenDayEffortState extends SevenDayEffortState {
  const factory _SevenDayEffortState(
      {final SevenDayEffortStatsEntity? stats,
      final DateTime? selectedDate,
      final bool isLoading,
      final String? errorMessage}) = _$SevenDayEffortStateImpl;
  const _SevenDayEffortState._() : super._();

  @override
  SevenDayEffortStatsEntity? get stats;
  @override
  DateTime? get selectedDate;
  @override
  bool get isLoading;
  @override
  String? get errorMessage;

  /// Create a copy of SevenDayEffortState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SevenDayEffortStateImplCopyWith<_$SevenDayEffortStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
