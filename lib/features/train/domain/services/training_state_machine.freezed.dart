// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_state_machine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$StateTransitionResult {
  TrainingSessionState get newState => throw _privateConstructorUsedError;
  List<TrainingEventEntity> get eventsToGenerate =>
      throw _privateConstructorUsedError;
  bool get shouldSwitchHand => throw _privateConstructorUsedError;
  String? get stateMessage => throw _privateConstructorUsedError;

  /// Create a copy of StateTransitionResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $StateTransitionResultCopyWith<StateTransitionResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StateTransitionResultCopyWith<$Res> {
  factory $StateTransitionResultCopyWith(StateTransitionResult value,
          $Res Function(StateTransitionResult) then) =
      _$StateTransitionResultCopyWithImpl<$Res, StateTransitionResult>;
  @useResult
  $Res call(
      {TrainingSessionState newState,
      List<TrainingEventEntity> eventsToGenerate,
      bool shouldSwitchHand,
      String? stateMessage});
}

/// @nodoc
class _$StateTransitionResultCopyWithImpl<$Res,
        $Val extends StateTransitionResult>
    implements $StateTransitionResultCopyWith<$Res> {
  _$StateTransitionResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of StateTransitionResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? newState = null,
    Object? eventsToGenerate = null,
    Object? shouldSwitchHand = null,
    Object? stateMessage = freezed,
  }) {
    return _then(_value.copyWith(
      newState: null == newState
          ? _value.newState
          : newState // ignore: cast_nullable_to_non_nullable
              as TrainingSessionState,
      eventsToGenerate: null == eventsToGenerate
          ? _value.eventsToGenerate
          : eventsToGenerate // ignore: cast_nullable_to_non_nullable
              as List<TrainingEventEntity>,
      shouldSwitchHand: null == shouldSwitchHand
          ? _value.shouldSwitchHand
          : shouldSwitchHand // ignore: cast_nullable_to_non_nullable
              as bool,
      stateMessage: freezed == stateMessage
          ? _value.stateMessage
          : stateMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$StateTransitionResultImplCopyWith<$Res>
    implements $StateTransitionResultCopyWith<$Res> {
  factory _$$StateTransitionResultImplCopyWith(
          _$StateTransitionResultImpl value,
          $Res Function(_$StateTransitionResultImpl) then) =
      __$$StateTransitionResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {TrainingSessionState newState,
      List<TrainingEventEntity> eventsToGenerate,
      bool shouldSwitchHand,
      String? stateMessage});
}

/// @nodoc
class __$$StateTransitionResultImplCopyWithImpl<$Res>
    extends _$StateTransitionResultCopyWithImpl<$Res,
        _$StateTransitionResultImpl>
    implements _$$StateTransitionResultImplCopyWith<$Res> {
  __$$StateTransitionResultImplCopyWithImpl(_$StateTransitionResultImpl _value,
      $Res Function(_$StateTransitionResultImpl) _then)
      : super(_value, _then);

  /// Create a copy of StateTransitionResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? newState = null,
    Object? eventsToGenerate = null,
    Object? shouldSwitchHand = null,
    Object? stateMessage = freezed,
  }) {
    return _then(_$StateTransitionResultImpl(
      newState: null == newState
          ? _value.newState
          : newState // ignore: cast_nullable_to_non_nullable
              as TrainingSessionState,
      eventsToGenerate: null == eventsToGenerate
          ? _value._eventsToGenerate
          : eventsToGenerate // ignore: cast_nullable_to_non_nullable
              as List<TrainingEventEntity>,
      shouldSwitchHand: null == shouldSwitchHand
          ? _value.shouldSwitchHand
          : shouldSwitchHand // ignore: cast_nullable_to_non_nullable
              as bool,
      stateMessage: freezed == stateMessage
          ? _value.stateMessage
          : stateMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$StateTransitionResultImpl
    with DiagnosticableTreeMixin
    implements _StateTransitionResult {
  const _$StateTransitionResultImpl(
      {required this.newState,
      required final List<TrainingEventEntity> eventsToGenerate,
      this.shouldSwitchHand = false,
      this.stateMessage})
      : _eventsToGenerate = eventsToGenerate;

  @override
  final TrainingSessionState newState;
  final List<TrainingEventEntity> _eventsToGenerate;
  @override
  List<TrainingEventEntity> get eventsToGenerate {
    if (_eventsToGenerate is EqualUnmodifiableListView)
      return _eventsToGenerate;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_eventsToGenerate);
  }

  @override
  @JsonKey()
  final bool shouldSwitchHand;
  @override
  final String? stateMessage;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'StateTransitionResult(newState: $newState, eventsToGenerate: $eventsToGenerate, shouldSwitchHand: $shouldSwitchHand, stateMessage: $stateMessage)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'StateTransitionResult'))
      ..add(DiagnosticsProperty('newState', newState))
      ..add(DiagnosticsProperty('eventsToGenerate', eventsToGenerate))
      ..add(DiagnosticsProperty('shouldSwitchHand', shouldSwitchHand))
      ..add(DiagnosticsProperty('stateMessage', stateMessage));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StateTransitionResultImpl &&
            (identical(other.newState, newState) ||
                other.newState == newState) &&
            const DeepCollectionEquality()
                .equals(other._eventsToGenerate, _eventsToGenerate) &&
            (identical(other.shouldSwitchHand, shouldSwitchHand) ||
                other.shouldSwitchHand == shouldSwitchHand) &&
            (identical(other.stateMessage, stateMessage) ||
                other.stateMessage == stateMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      newState,
      const DeepCollectionEquality().hash(_eventsToGenerate),
      shouldSwitchHand,
      stateMessage);

  /// Create a copy of StateTransitionResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$StateTransitionResultImplCopyWith<_$StateTransitionResultImpl>
      get copyWith => __$$StateTransitionResultImplCopyWithImpl<
          _$StateTransitionResultImpl>(this, _$identity);
}

abstract class _StateTransitionResult implements StateTransitionResult {
  const factory _StateTransitionResult(
      {required final TrainingSessionState newState,
      required final List<TrainingEventEntity> eventsToGenerate,
      final bool shouldSwitchHand,
      final String? stateMessage}) = _$StateTransitionResultImpl;

  @override
  TrainingSessionState get newState;
  @override
  List<TrainingEventEntity> get eventsToGenerate;
  @override
  bool get shouldSwitchHand;
  @override
  String? get stateMessage;

  /// Create a copy of StateTransitionResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$StateTransitionResultImplCopyWith<_$StateTransitionResultImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TrainingStateContext {
  String get trainingMode => throw _privateConstructorUsedError;
  double get currentForce => throw _privateConstructorUsedError;
  double get previousForce => throw _privateConstructorUsedError;
  HandSelection get currentHand => throw _privateConstructorUsedError;
  int get currentSampleIndex => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;
  bool get isManualRest => throw _privateConstructorUsedError;
  bool get isAppPaused => throw _privateConstructorUsedError;
  double get forceThreshold => throw _privateConstructorUsedError;
  Duration get restDetectionDuration => throw _privateConstructorUsedError;

  /// Create a copy of TrainingStateContext
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingStateContextCopyWith<TrainingStateContext> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingStateContextCopyWith<$Res> {
  factory $TrainingStateContextCopyWith(TrainingStateContext value,
          $Res Function(TrainingStateContext) then) =
      _$TrainingStateContextCopyWithImpl<$Res, TrainingStateContext>;
  @useResult
  $Res call(
      {String trainingMode,
      double currentForce,
      double previousForce,
      HandSelection currentHand,
      int currentSampleIndex,
      DateTime timestamp,
      bool isManualRest,
      bool isAppPaused,
      double forceThreshold,
      Duration restDetectionDuration});
}

/// @nodoc
class _$TrainingStateContextCopyWithImpl<$Res,
        $Val extends TrainingStateContext>
    implements $TrainingStateContextCopyWith<$Res> {
  _$TrainingStateContextCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingStateContext
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trainingMode = null,
    Object? currentForce = null,
    Object? previousForce = null,
    Object? currentHand = null,
    Object? currentSampleIndex = null,
    Object? timestamp = null,
    Object? isManualRest = null,
    Object? isAppPaused = null,
    Object? forceThreshold = null,
    Object? restDetectionDuration = null,
  }) {
    return _then(_value.copyWith(
      trainingMode: null == trainingMode
          ? _value.trainingMode
          : trainingMode // ignore: cast_nullable_to_non_nullable
              as String,
      currentForce: null == currentForce
          ? _value.currentForce
          : currentForce // ignore: cast_nullable_to_non_nullable
              as double,
      previousForce: null == previousForce
          ? _value.previousForce
          : previousForce // ignore: cast_nullable_to_non_nullable
              as double,
      currentHand: null == currentHand
          ? _value.currentHand
          : currentHand // ignore: cast_nullable_to_non_nullable
              as HandSelection,
      currentSampleIndex: null == currentSampleIndex
          ? _value.currentSampleIndex
          : currentSampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isManualRest: null == isManualRest
          ? _value.isManualRest
          : isManualRest // ignore: cast_nullable_to_non_nullable
              as bool,
      isAppPaused: null == isAppPaused
          ? _value.isAppPaused
          : isAppPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      forceThreshold: null == forceThreshold
          ? _value.forceThreshold
          : forceThreshold // ignore: cast_nullable_to_non_nullable
              as double,
      restDetectionDuration: null == restDetectionDuration
          ? _value.restDetectionDuration
          : restDetectionDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingStateContextImplCopyWith<$Res>
    implements $TrainingStateContextCopyWith<$Res> {
  factory _$$TrainingStateContextImplCopyWith(_$TrainingStateContextImpl value,
          $Res Function(_$TrainingStateContextImpl) then) =
      __$$TrainingStateContextImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String trainingMode,
      double currentForce,
      double previousForce,
      HandSelection currentHand,
      int currentSampleIndex,
      DateTime timestamp,
      bool isManualRest,
      bool isAppPaused,
      double forceThreshold,
      Duration restDetectionDuration});
}

/// @nodoc
class __$$TrainingStateContextImplCopyWithImpl<$Res>
    extends _$TrainingStateContextCopyWithImpl<$Res, _$TrainingStateContextImpl>
    implements _$$TrainingStateContextImplCopyWith<$Res> {
  __$$TrainingStateContextImplCopyWithImpl(_$TrainingStateContextImpl _value,
      $Res Function(_$TrainingStateContextImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingStateContext
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? trainingMode = null,
    Object? currentForce = null,
    Object? previousForce = null,
    Object? currentHand = null,
    Object? currentSampleIndex = null,
    Object? timestamp = null,
    Object? isManualRest = null,
    Object? isAppPaused = null,
    Object? forceThreshold = null,
    Object? restDetectionDuration = null,
  }) {
    return _then(_$TrainingStateContextImpl(
      trainingMode: null == trainingMode
          ? _value.trainingMode
          : trainingMode // ignore: cast_nullable_to_non_nullable
              as String,
      currentForce: null == currentForce
          ? _value.currentForce
          : currentForce // ignore: cast_nullable_to_non_nullable
              as double,
      previousForce: null == previousForce
          ? _value.previousForce
          : previousForce // ignore: cast_nullable_to_non_nullable
              as double,
      currentHand: null == currentHand
          ? _value.currentHand
          : currentHand // ignore: cast_nullable_to_non_nullable
              as HandSelection,
      currentSampleIndex: null == currentSampleIndex
          ? _value.currentSampleIndex
          : currentSampleIndex // ignore: cast_nullable_to_non_nullable
              as int,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isManualRest: null == isManualRest
          ? _value.isManualRest
          : isManualRest // ignore: cast_nullable_to_non_nullable
              as bool,
      isAppPaused: null == isAppPaused
          ? _value.isAppPaused
          : isAppPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      forceThreshold: null == forceThreshold
          ? _value.forceThreshold
          : forceThreshold // ignore: cast_nullable_to_non_nullable
              as double,
      restDetectionDuration: null == restDetectionDuration
          ? _value.restDetectionDuration
          : restDetectionDuration // ignore: cast_nullable_to_non_nullable
              as Duration,
    ));
  }
}

/// @nodoc

class _$TrainingStateContextImpl
    with DiagnosticableTreeMixin
    implements _TrainingStateContext {
  const _$TrainingStateContextImpl(
      {required this.trainingMode,
      required this.currentForce,
      required this.previousForce,
      required this.currentHand,
      required this.currentSampleIndex,
      required this.timestamp,
      this.isManualRest = false,
      this.isAppPaused = false,
      this.forceThreshold = 5.0,
      this.restDetectionDuration = const Duration(seconds: 1)});

  @override
  final String trainingMode;
  @override
  final double currentForce;
  @override
  final double previousForce;
  @override
  final HandSelection currentHand;
  @override
  final int currentSampleIndex;
  @override
  final DateTime timestamp;
  @override
  @JsonKey()
  final bool isManualRest;
  @override
  @JsonKey()
  final bool isAppPaused;
  @override
  @JsonKey()
  final double forceThreshold;
  @override
  @JsonKey()
  final Duration restDetectionDuration;

  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) {
    return 'TrainingStateContext(trainingMode: $trainingMode, currentForce: $currentForce, previousForce: $previousForce, currentHand: $currentHand, currentSampleIndex: $currentSampleIndex, timestamp: $timestamp, isManualRest: $isManualRest, isAppPaused: $isAppPaused, forceThreshold: $forceThreshold, restDetectionDuration: $restDetectionDuration)';
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty('type', 'TrainingStateContext'))
      ..add(DiagnosticsProperty('trainingMode', trainingMode))
      ..add(DiagnosticsProperty('currentForce', currentForce))
      ..add(DiagnosticsProperty('previousForce', previousForce))
      ..add(DiagnosticsProperty('currentHand', currentHand))
      ..add(DiagnosticsProperty('currentSampleIndex', currentSampleIndex))
      ..add(DiagnosticsProperty('timestamp', timestamp))
      ..add(DiagnosticsProperty('isManualRest', isManualRest))
      ..add(DiagnosticsProperty('isAppPaused', isAppPaused))
      ..add(DiagnosticsProperty('forceThreshold', forceThreshold))
      ..add(
          DiagnosticsProperty('restDetectionDuration', restDetectionDuration));
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingStateContextImpl &&
            (identical(other.trainingMode, trainingMode) ||
                other.trainingMode == trainingMode) &&
            (identical(other.currentForce, currentForce) ||
                other.currentForce == currentForce) &&
            (identical(other.previousForce, previousForce) ||
                other.previousForce == previousForce) &&
            (identical(other.currentHand, currentHand) ||
                other.currentHand == currentHand) &&
            (identical(other.currentSampleIndex, currentSampleIndex) ||
                other.currentSampleIndex == currentSampleIndex) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.isManualRest, isManualRest) ||
                other.isManualRest == isManualRest) &&
            (identical(other.isAppPaused, isAppPaused) ||
                other.isAppPaused == isAppPaused) &&
            (identical(other.forceThreshold, forceThreshold) ||
                other.forceThreshold == forceThreshold) &&
            (identical(other.restDetectionDuration, restDetectionDuration) ||
                other.restDetectionDuration == restDetectionDuration));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      trainingMode,
      currentForce,
      previousForce,
      currentHand,
      currentSampleIndex,
      timestamp,
      isManualRest,
      isAppPaused,
      forceThreshold,
      restDetectionDuration);

  /// Create a copy of TrainingStateContext
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingStateContextImplCopyWith<_$TrainingStateContextImpl>
      get copyWith =>
          __$$TrainingStateContextImplCopyWithImpl<_$TrainingStateContextImpl>(
              this, _$identity);
}

abstract class _TrainingStateContext implements TrainingStateContext {
  const factory _TrainingStateContext(
      {required final String trainingMode,
      required final double currentForce,
      required final double previousForce,
      required final HandSelection currentHand,
      required final int currentSampleIndex,
      required final DateTime timestamp,
      final bool isManualRest,
      final bool isAppPaused,
      final double forceThreshold,
      final Duration restDetectionDuration}) = _$TrainingStateContextImpl;

  @override
  String get trainingMode;
  @override
  double get currentForce;
  @override
  double get previousForce;
  @override
  HandSelection get currentHand;
  @override
  int get currentSampleIndex;
  @override
  DateTime get timestamp;
  @override
  bool get isManualRest;
  @override
  bool get isAppPaused;
  @override
  double get forceThreshold;
  @override
  Duration get restDetectionDuration;

  /// Create a copy of TrainingStateContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingStateContextImplCopyWith<_$TrainingStateContextImpl>
      get copyWith => throw _privateConstructorUsedError;
}
