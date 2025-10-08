// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_session_state_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingSessionStateEntity {
  String get profileId => throw _privateConstructorUsedError;
  List<RepetitionEntity> get repetitions => throw _privateConstructorUsedError;
  int get currentRepIndex => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  bool get isCompleted => throw _privateConstructorUsedError;
  bool get isInHoldPhase => throw _privateConstructorUsedError;
  bool get isShowingDown => throw _privateConstructorUsedError;
  bool get isFailedDown => throw _privateConstructorUsedError;
  bool get isInRestPhase => throw _privateConstructorUsedError;
  bool get shouldShowInitialPull => throw _privateConstructorUsedError;
  int get remainingHoldTime => throw _privateConstructorUsedError;
  int get remainingRestTime => throw _privateConstructorUsedError;
  DateTime? get sessionStartTime =>
      throw _privateConstructorUsedError; // Set once when session starts (never resets)
  DateTime? get repStartTime =>
      throw _privateConstructorUsedError; // Reset per-rep
  bool get skipRepTriggered => throw _privateConstructorUsedError;

  /// Create a copy of TrainingSessionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingSessionStateEntityCopyWith<TrainingSessionStateEntity>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingSessionStateEntityCopyWith<$Res> {
  factory $TrainingSessionStateEntityCopyWith(TrainingSessionStateEntity value,
          $Res Function(TrainingSessionStateEntity) then) =
      _$TrainingSessionStateEntityCopyWithImpl<$Res,
          TrainingSessionStateEntity>;
  @useResult
  $Res call(
      {String profileId,
      List<RepetitionEntity> repetitions,
      int currentRepIndex,
      bool isActive,
      bool isCompleted,
      bool isInHoldPhase,
      bool isShowingDown,
      bool isFailedDown,
      bool isInRestPhase,
      bool shouldShowInitialPull,
      int remainingHoldTime,
      int remainingRestTime,
      DateTime? sessionStartTime,
      DateTime? repStartTime,
      bool skipRepTriggered});
}

/// @nodoc
class _$TrainingSessionStateEntityCopyWithImpl<$Res,
        $Val extends TrainingSessionStateEntity>
    implements $TrainingSessionStateEntityCopyWith<$Res> {
  _$TrainingSessionStateEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingSessionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profileId = null,
    Object? repetitions = null,
    Object? currentRepIndex = null,
    Object? isActive = null,
    Object? isCompleted = null,
    Object? isInHoldPhase = null,
    Object? isShowingDown = null,
    Object? isFailedDown = null,
    Object? isInRestPhase = null,
    Object? shouldShowInitialPull = null,
    Object? remainingHoldTime = null,
    Object? remainingRestTime = null,
    Object? sessionStartTime = freezed,
    Object? repStartTime = freezed,
    Object? skipRepTriggered = null,
  }) {
    return _then(_value.copyWith(
      profileId: null == profileId
          ? _value.profileId
          : profileId // ignore: cast_nullable_to_non_nullable
              as String,
      repetitions: null == repetitions
          ? _value.repetitions
          : repetitions // ignore: cast_nullable_to_non_nullable
              as List<RepetitionEntity>,
      currentRepIndex: null == currentRepIndex
          ? _value.currentRepIndex
          : currentRepIndex // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isCompleted: null == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      isInHoldPhase: null == isInHoldPhase
          ? _value.isInHoldPhase
          : isInHoldPhase // ignore: cast_nullable_to_non_nullable
              as bool,
      isShowingDown: null == isShowingDown
          ? _value.isShowingDown
          : isShowingDown // ignore: cast_nullable_to_non_nullable
              as bool,
      isFailedDown: null == isFailedDown
          ? _value.isFailedDown
          : isFailedDown // ignore: cast_nullable_to_non_nullable
              as bool,
      isInRestPhase: null == isInRestPhase
          ? _value.isInRestPhase
          : isInRestPhase // ignore: cast_nullable_to_non_nullable
              as bool,
      shouldShowInitialPull: null == shouldShowInitialPull
          ? _value.shouldShowInitialPull
          : shouldShowInitialPull // ignore: cast_nullable_to_non_nullable
              as bool,
      remainingHoldTime: null == remainingHoldTime
          ? _value.remainingHoldTime
          : remainingHoldTime // ignore: cast_nullable_to_non_nullable
              as int,
      remainingRestTime: null == remainingRestTime
          ? _value.remainingRestTime
          : remainingRestTime // ignore: cast_nullable_to_non_nullable
              as int,
      sessionStartTime: freezed == sessionStartTime
          ? _value.sessionStartTime
          : sessionStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      repStartTime: freezed == repStartTime
          ? _value.repStartTime
          : repStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      skipRepTriggered: null == skipRepTriggered
          ? _value.skipRepTriggered
          : skipRepTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingSessionStateEntityImplCopyWith<$Res>
    implements $TrainingSessionStateEntityCopyWith<$Res> {
  factory _$$TrainingSessionStateEntityImplCopyWith(
          _$TrainingSessionStateEntityImpl value,
          $Res Function(_$TrainingSessionStateEntityImpl) then) =
      __$$TrainingSessionStateEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String profileId,
      List<RepetitionEntity> repetitions,
      int currentRepIndex,
      bool isActive,
      bool isCompleted,
      bool isInHoldPhase,
      bool isShowingDown,
      bool isFailedDown,
      bool isInRestPhase,
      bool shouldShowInitialPull,
      int remainingHoldTime,
      int remainingRestTime,
      DateTime? sessionStartTime,
      DateTime? repStartTime,
      bool skipRepTriggered});
}

/// @nodoc
class __$$TrainingSessionStateEntityImplCopyWithImpl<$Res>
    extends _$TrainingSessionStateEntityCopyWithImpl<$Res,
        _$TrainingSessionStateEntityImpl>
    implements _$$TrainingSessionStateEntityImplCopyWith<$Res> {
  __$$TrainingSessionStateEntityImplCopyWithImpl(
      _$TrainingSessionStateEntityImpl _value,
      $Res Function(_$TrainingSessionStateEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingSessionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? profileId = null,
    Object? repetitions = null,
    Object? currentRepIndex = null,
    Object? isActive = null,
    Object? isCompleted = null,
    Object? isInHoldPhase = null,
    Object? isShowingDown = null,
    Object? isFailedDown = null,
    Object? isInRestPhase = null,
    Object? shouldShowInitialPull = null,
    Object? remainingHoldTime = null,
    Object? remainingRestTime = null,
    Object? sessionStartTime = freezed,
    Object? repStartTime = freezed,
    Object? skipRepTriggered = null,
  }) {
    return _then(_$TrainingSessionStateEntityImpl(
      profileId: null == profileId
          ? _value.profileId
          : profileId // ignore: cast_nullable_to_non_nullable
              as String,
      repetitions: null == repetitions
          ? _value._repetitions
          : repetitions // ignore: cast_nullable_to_non_nullable
              as List<RepetitionEntity>,
      currentRepIndex: null == currentRepIndex
          ? _value.currentRepIndex
          : currentRepIndex // ignore: cast_nullable_to_non_nullable
              as int,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isCompleted: null == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      isInHoldPhase: null == isInHoldPhase
          ? _value.isInHoldPhase
          : isInHoldPhase // ignore: cast_nullable_to_non_nullable
              as bool,
      isShowingDown: null == isShowingDown
          ? _value.isShowingDown
          : isShowingDown // ignore: cast_nullable_to_non_nullable
              as bool,
      isFailedDown: null == isFailedDown
          ? _value.isFailedDown
          : isFailedDown // ignore: cast_nullable_to_non_nullable
              as bool,
      isInRestPhase: null == isInRestPhase
          ? _value.isInRestPhase
          : isInRestPhase // ignore: cast_nullable_to_non_nullable
              as bool,
      shouldShowInitialPull: null == shouldShowInitialPull
          ? _value.shouldShowInitialPull
          : shouldShowInitialPull // ignore: cast_nullable_to_non_nullable
              as bool,
      remainingHoldTime: null == remainingHoldTime
          ? _value.remainingHoldTime
          : remainingHoldTime // ignore: cast_nullable_to_non_nullable
              as int,
      remainingRestTime: null == remainingRestTime
          ? _value.remainingRestTime
          : remainingRestTime // ignore: cast_nullable_to_non_nullable
              as int,
      sessionStartTime: freezed == sessionStartTime
          ? _value.sessionStartTime
          : sessionStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      repStartTime: freezed == repStartTime
          ? _value.repStartTime
          : repStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      skipRepTriggered: null == skipRepTriggered
          ? _value.skipRepTriggered
          : skipRepTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$TrainingSessionStateEntityImpl extends _TrainingSessionStateEntity {
  const _$TrainingSessionStateEntityImpl(
      {required this.profileId,
      required final List<RepetitionEntity> repetitions,
      this.currentRepIndex = 0,
      this.isActive = false,
      this.isCompleted = false,
      this.isInHoldPhase = false,
      this.isShowingDown = false,
      this.isFailedDown = false,
      this.isInRestPhase = false,
      this.shouldShowInitialPull = false,
      this.remainingHoldTime = 0,
      this.remainingRestTime = 0,
      this.sessionStartTime,
      this.repStartTime,
      this.skipRepTriggered = false})
      : _repetitions = repetitions,
        super._();

  @override
  final String profileId;
  final List<RepetitionEntity> _repetitions;
  @override
  List<RepetitionEntity> get repetitions {
    if (_repetitions is EqualUnmodifiableListView) return _repetitions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_repetitions);
  }

  @override
  @JsonKey()
  final int currentRepIndex;
  @override
  @JsonKey()
  final bool isActive;
  @override
  @JsonKey()
  final bool isCompleted;
  @override
  @JsonKey()
  final bool isInHoldPhase;
  @override
  @JsonKey()
  final bool isShowingDown;
  @override
  @JsonKey()
  final bool isFailedDown;
  @override
  @JsonKey()
  final bool isInRestPhase;
  @override
  @JsonKey()
  final bool shouldShowInitialPull;
  @override
  @JsonKey()
  final int remainingHoldTime;
  @override
  @JsonKey()
  final int remainingRestTime;
  @override
  final DateTime? sessionStartTime;
// Set once when session starts (never resets)
  @override
  final DateTime? repStartTime;
// Reset per-rep
  @override
  @JsonKey()
  final bool skipRepTriggered;

  @override
  String toString() {
    return 'TrainingSessionStateEntity(profileId: $profileId, repetitions: $repetitions, currentRepIndex: $currentRepIndex, isActive: $isActive, isCompleted: $isCompleted, isInHoldPhase: $isInHoldPhase, isShowingDown: $isShowingDown, isFailedDown: $isFailedDown, isInRestPhase: $isInRestPhase, shouldShowInitialPull: $shouldShowInitialPull, remainingHoldTime: $remainingHoldTime, remainingRestTime: $remainingRestTime, sessionStartTime: $sessionStartTime, repStartTime: $repStartTime, skipRepTriggered: $skipRepTriggered)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingSessionStateEntityImpl &&
            (identical(other.profileId, profileId) ||
                other.profileId == profileId) &&
            const DeepCollectionEquality()
                .equals(other._repetitions, _repetitions) &&
            (identical(other.currentRepIndex, currentRepIndex) ||
                other.currentRepIndex == currentRepIndex) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.isInHoldPhase, isInHoldPhase) ||
                other.isInHoldPhase == isInHoldPhase) &&
            (identical(other.isShowingDown, isShowingDown) ||
                other.isShowingDown == isShowingDown) &&
            (identical(other.isFailedDown, isFailedDown) ||
                other.isFailedDown == isFailedDown) &&
            (identical(other.isInRestPhase, isInRestPhase) ||
                other.isInRestPhase == isInRestPhase) &&
            (identical(other.shouldShowInitialPull, shouldShowInitialPull) ||
                other.shouldShowInitialPull == shouldShowInitialPull) &&
            (identical(other.remainingHoldTime, remainingHoldTime) ||
                other.remainingHoldTime == remainingHoldTime) &&
            (identical(other.remainingRestTime, remainingRestTime) ||
                other.remainingRestTime == remainingRestTime) &&
            (identical(other.sessionStartTime, sessionStartTime) ||
                other.sessionStartTime == sessionStartTime) &&
            (identical(other.repStartTime, repStartTime) ||
                other.repStartTime == repStartTime) &&
            (identical(other.skipRepTriggered, skipRepTriggered) ||
                other.skipRepTriggered == skipRepTriggered));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      profileId,
      const DeepCollectionEquality().hash(_repetitions),
      currentRepIndex,
      isActive,
      isCompleted,
      isInHoldPhase,
      isShowingDown,
      isFailedDown,
      isInRestPhase,
      shouldShowInitialPull,
      remainingHoldTime,
      remainingRestTime,
      sessionStartTime,
      repStartTime,
      skipRepTriggered);

  /// Create a copy of TrainingSessionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingSessionStateEntityImplCopyWith<_$TrainingSessionStateEntityImpl>
      get copyWith => __$$TrainingSessionStateEntityImplCopyWithImpl<
          _$TrainingSessionStateEntityImpl>(this, _$identity);
}

abstract class _TrainingSessionStateEntity extends TrainingSessionStateEntity {
  const factory _TrainingSessionStateEntity(
      {required final String profileId,
      required final List<RepetitionEntity> repetitions,
      final int currentRepIndex,
      final bool isActive,
      final bool isCompleted,
      final bool isInHoldPhase,
      final bool isShowingDown,
      final bool isFailedDown,
      final bool isInRestPhase,
      final bool shouldShowInitialPull,
      final int remainingHoldTime,
      final int remainingRestTime,
      final DateTime? sessionStartTime,
      final DateTime? repStartTime,
      final bool skipRepTriggered}) = _$TrainingSessionStateEntityImpl;
  const _TrainingSessionStateEntity._() : super._();

  @override
  String get profileId;
  @override
  List<RepetitionEntity> get repetitions;
  @override
  int get currentRepIndex;
  @override
  bool get isActive;
  @override
  bool get isCompleted;
  @override
  bool get isInHoldPhase;
  @override
  bool get isShowingDown;
  @override
  bool get isFailedDown;
  @override
  bool get isInRestPhase;
  @override
  bool get shouldShowInitialPull;
  @override
  int get remainingHoldTime;
  @override
  int get remainingRestTime;
  @override
  DateTime? get sessionStartTime; // Set once when session starts (never resets)
  @override
  DateTime? get repStartTime; // Reset per-rep
  @override
  bool get skipRepTriggered;

  /// Create a copy of TrainingSessionStateEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingSessionStateEntityImplCopyWith<_$TrainingSessionStateEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}
