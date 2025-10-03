// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'training_session_entity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrainingSessionEntity {
  String get sessionId => throw _privateConstructorUsedError;
  String get deviceId => throw _privateConstructorUsedError;
  DateTime get startTime => throw _privateConstructorUsedError;
  DateTime? get endTime => throw _privateConstructorUsedError;
  TrainingSessionStatus get status => throw _privateConstructorUsedError;
  List<TrainingDataPointEntity> get dataPoints =>
      throw _privateConstructorUsedError;
  double get currentValue => throw _privateConstructorUsedError;
  double get minValue => throw _privateConstructorUsedError;
  double get maxValue => throw _privateConstructorUsedError;
  double get leftMaxValue => throw _privateConstructorUsedError;
  double get rightMaxValue => throw _privateConstructorUsedError;
  double get leftEffortTotal => throw _privateConstructorUsedError;
  double get rightEffortTotal => throw _privateConstructorUsedError;
  double get averageValue => throw _privateConstructorUsedError;
  int get totalSamples => throw _privateConstructorUsedError;
  int get currentGestureState => throw _privateConstructorUsedError;
  int get totalGestureEvents => throw _privateConstructorUsedError;
  List<DateTime> get gestureEventTimes => throw _privateConstructorUsedError;
  DateTime? get lastGestureTime => throw _privateConstructorUsedError;
  double get currentLeftVoltage => throw _privateConstructorUsedError;
  double get currentRightVoltage => throw _privateConstructorUsedError;
  bool get hallTriggered => throw _privateConstructorUsedError;
  String? get errorMessage =>
      throw _privateConstructorUsedError; // Tare functionality tracking
  bool get isTareInProgress => throw _privateConstructorUsedError;
  double get tareOffset =>
      throw _privateConstructorUsedError; // Endurance session progress tracking - separate for each hand
  int get leftCurrentSet => throw _privateConstructorUsedError;
  int get leftCurrentRep => throw _privateConstructorUsedError;
  int get leftTotalSets => throw _privateConstructorUsedError;
  int get leftTotalRepsInCurrentSet => throw _privateConstructorUsedError;
  int get rightCurrentSet => throw _privateConstructorUsedError;
  int get rightCurrentRep => throw _privateConstructorUsedError;
  int get rightTotalSets => throw _privateConstructorUsedError;
  int get rightTotalRepsInCurrentSet =>
      throw _privateConstructorUsedError; // Failed rep tracking
  int get leftFailedReps => throw _privateConstructorUsedError;
  int get rightFailedReps => throw _privateConstructorUsedError;
  bool get isCurrentRepFailed =>
      throw _privateConstructorUsedError; // Timing tracking for current rep
  DateTime? get currentRepStartTime => throw _privateConstructorUsedError;
  int get totalWorkTimeSeconds =>
      throw _privateConstructorUsedError; // Per-rep data collection
  Map<String, dynamic> get perRepData =>
      throw _privateConstructorUsedError; // Temporal data blob for high-frequency data
  Uint8List? get temporalDataBlob => throw _privateConstructorUsedError;

  /// Create a copy of TrainingSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingSessionEntityCopyWith<TrainingSessionEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingSessionEntityCopyWith<$Res> {
  factory $TrainingSessionEntityCopyWith(TrainingSessionEntity value,
          $Res Function(TrainingSessionEntity) then) =
      _$TrainingSessionEntityCopyWithImpl<$Res, TrainingSessionEntity>;
  @useResult
  $Res call(
      {String sessionId,
      String deviceId,
      DateTime startTime,
      DateTime? endTime,
      TrainingSessionStatus status,
      List<TrainingDataPointEntity> dataPoints,
      double currentValue,
      double minValue,
      double maxValue,
      double leftMaxValue,
      double rightMaxValue,
      double leftEffortTotal,
      double rightEffortTotal,
      double averageValue,
      int totalSamples,
      int currentGestureState,
      int totalGestureEvents,
      List<DateTime> gestureEventTimes,
      DateTime? lastGestureTime,
      double currentLeftVoltage,
      double currentRightVoltage,
      bool hallTriggered,
      String? errorMessage,
      bool isTareInProgress,
      double tareOffset,
      int leftCurrentSet,
      int leftCurrentRep,
      int leftTotalSets,
      int leftTotalRepsInCurrentSet,
      int rightCurrentSet,
      int rightCurrentRep,
      int rightTotalSets,
      int rightTotalRepsInCurrentSet,
      int leftFailedReps,
      int rightFailedReps,
      bool isCurrentRepFailed,
      DateTime? currentRepStartTime,
      int totalWorkTimeSeconds,
      Map<String, dynamic> perRepData,
      Uint8List? temporalDataBlob});
}

/// @nodoc
class _$TrainingSessionEntityCopyWithImpl<$Res,
        $Val extends TrainingSessionEntity>
    implements $TrainingSessionEntityCopyWith<$Res> {
  _$TrainingSessionEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? deviceId = null,
    Object? startTime = null,
    Object? endTime = freezed,
    Object? status = null,
    Object? dataPoints = null,
    Object? currentValue = null,
    Object? minValue = null,
    Object? maxValue = null,
    Object? leftMaxValue = null,
    Object? rightMaxValue = null,
    Object? leftEffortTotal = null,
    Object? rightEffortTotal = null,
    Object? averageValue = null,
    Object? totalSamples = null,
    Object? currentGestureState = null,
    Object? totalGestureEvents = null,
    Object? gestureEventTimes = null,
    Object? lastGestureTime = freezed,
    Object? currentLeftVoltage = null,
    Object? currentRightVoltage = null,
    Object? hallTriggered = null,
    Object? errorMessage = freezed,
    Object? isTareInProgress = null,
    Object? tareOffset = null,
    Object? leftCurrentSet = null,
    Object? leftCurrentRep = null,
    Object? leftTotalSets = null,
    Object? leftTotalRepsInCurrentSet = null,
    Object? rightCurrentSet = null,
    Object? rightCurrentRep = null,
    Object? rightTotalSets = null,
    Object? rightTotalRepsInCurrentSet = null,
    Object? leftFailedReps = null,
    Object? rightFailedReps = null,
    Object? isCurrentRepFailed = null,
    Object? currentRepStartTime = freezed,
    Object? totalWorkTimeSeconds = null,
    Object? perRepData = null,
    Object? temporalDataBlob = freezed,
  }) {
    return _then(_value.copyWith(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endTime: freezed == endTime
          ? _value.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as TrainingSessionStatus,
      dataPoints: null == dataPoints
          ? _value.dataPoints
          : dataPoints // ignore: cast_nullable_to_non_nullable
              as List<TrainingDataPointEntity>,
      currentValue: null == currentValue
          ? _value.currentValue
          : currentValue // ignore: cast_nullable_to_non_nullable
              as double,
      minValue: null == minValue
          ? _value.minValue
          : minValue // ignore: cast_nullable_to_non_nullable
              as double,
      maxValue: null == maxValue
          ? _value.maxValue
          : maxValue // ignore: cast_nullable_to_non_nullable
              as double,
      leftMaxValue: null == leftMaxValue
          ? _value.leftMaxValue
          : leftMaxValue // ignore: cast_nullable_to_non_nullable
              as double,
      rightMaxValue: null == rightMaxValue
          ? _value.rightMaxValue
          : rightMaxValue // ignore: cast_nullable_to_non_nullable
              as double,
      leftEffortTotal: null == leftEffortTotal
          ? _value.leftEffortTotal
          : leftEffortTotal // ignore: cast_nullable_to_non_nullable
              as double,
      rightEffortTotal: null == rightEffortTotal
          ? _value.rightEffortTotal
          : rightEffortTotal // ignore: cast_nullable_to_non_nullable
              as double,
      averageValue: null == averageValue
          ? _value.averageValue
          : averageValue // ignore: cast_nullable_to_non_nullable
              as double,
      totalSamples: null == totalSamples
          ? _value.totalSamples
          : totalSamples // ignore: cast_nullable_to_non_nullable
              as int,
      currentGestureState: null == currentGestureState
          ? _value.currentGestureState
          : currentGestureState // ignore: cast_nullable_to_non_nullable
              as int,
      totalGestureEvents: null == totalGestureEvents
          ? _value.totalGestureEvents
          : totalGestureEvents // ignore: cast_nullable_to_non_nullable
              as int,
      gestureEventTimes: null == gestureEventTimes
          ? _value.gestureEventTimes
          : gestureEventTimes // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      lastGestureTime: freezed == lastGestureTime
          ? _value.lastGestureTime
          : lastGestureTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      currentLeftVoltage: null == currentLeftVoltage
          ? _value.currentLeftVoltage
          : currentLeftVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      currentRightVoltage: null == currentRightVoltage
          ? _value.currentRightVoltage
          : currentRightVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      hallTriggered: null == hallTriggered
          ? _value.hallTriggered
          : hallTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      isTareInProgress: null == isTareInProgress
          ? _value.isTareInProgress
          : isTareInProgress // ignore: cast_nullable_to_non_nullable
              as bool,
      tareOffset: null == tareOffset
          ? _value.tareOffset
          : tareOffset // ignore: cast_nullable_to_non_nullable
              as double,
      leftCurrentSet: null == leftCurrentSet
          ? _value.leftCurrentSet
          : leftCurrentSet // ignore: cast_nullable_to_non_nullable
              as int,
      leftCurrentRep: null == leftCurrentRep
          ? _value.leftCurrentRep
          : leftCurrentRep // ignore: cast_nullable_to_non_nullable
              as int,
      leftTotalSets: null == leftTotalSets
          ? _value.leftTotalSets
          : leftTotalSets // ignore: cast_nullable_to_non_nullable
              as int,
      leftTotalRepsInCurrentSet: null == leftTotalRepsInCurrentSet
          ? _value.leftTotalRepsInCurrentSet
          : leftTotalRepsInCurrentSet // ignore: cast_nullable_to_non_nullable
              as int,
      rightCurrentSet: null == rightCurrentSet
          ? _value.rightCurrentSet
          : rightCurrentSet // ignore: cast_nullable_to_non_nullable
              as int,
      rightCurrentRep: null == rightCurrentRep
          ? _value.rightCurrentRep
          : rightCurrentRep // ignore: cast_nullable_to_non_nullable
              as int,
      rightTotalSets: null == rightTotalSets
          ? _value.rightTotalSets
          : rightTotalSets // ignore: cast_nullable_to_non_nullable
              as int,
      rightTotalRepsInCurrentSet: null == rightTotalRepsInCurrentSet
          ? _value.rightTotalRepsInCurrentSet
          : rightTotalRepsInCurrentSet // ignore: cast_nullable_to_non_nullable
              as int,
      leftFailedReps: null == leftFailedReps
          ? _value.leftFailedReps
          : leftFailedReps // ignore: cast_nullable_to_non_nullable
              as int,
      rightFailedReps: null == rightFailedReps
          ? _value.rightFailedReps
          : rightFailedReps // ignore: cast_nullable_to_non_nullable
              as int,
      isCurrentRepFailed: null == isCurrentRepFailed
          ? _value.isCurrentRepFailed
          : isCurrentRepFailed // ignore: cast_nullable_to_non_nullable
              as bool,
      currentRepStartTime: freezed == currentRepStartTime
          ? _value.currentRepStartTime
          : currentRepStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      totalWorkTimeSeconds: null == totalWorkTimeSeconds
          ? _value.totalWorkTimeSeconds
          : totalWorkTimeSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      perRepData: null == perRepData
          ? _value.perRepData
          : perRepData // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      temporalDataBlob: freezed == temporalDataBlob
          ? _value.temporalDataBlob
          : temporalDataBlob // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingSessionEntityImplCopyWith<$Res>
    implements $TrainingSessionEntityCopyWith<$Res> {
  factory _$$TrainingSessionEntityImplCopyWith(
          _$TrainingSessionEntityImpl value,
          $Res Function(_$TrainingSessionEntityImpl) then) =
      __$$TrainingSessionEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String sessionId,
      String deviceId,
      DateTime startTime,
      DateTime? endTime,
      TrainingSessionStatus status,
      List<TrainingDataPointEntity> dataPoints,
      double currentValue,
      double minValue,
      double maxValue,
      double leftMaxValue,
      double rightMaxValue,
      double leftEffortTotal,
      double rightEffortTotal,
      double averageValue,
      int totalSamples,
      int currentGestureState,
      int totalGestureEvents,
      List<DateTime> gestureEventTimes,
      DateTime? lastGestureTime,
      double currentLeftVoltage,
      double currentRightVoltage,
      bool hallTriggered,
      String? errorMessage,
      bool isTareInProgress,
      double tareOffset,
      int leftCurrentSet,
      int leftCurrentRep,
      int leftTotalSets,
      int leftTotalRepsInCurrentSet,
      int rightCurrentSet,
      int rightCurrentRep,
      int rightTotalSets,
      int rightTotalRepsInCurrentSet,
      int leftFailedReps,
      int rightFailedReps,
      bool isCurrentRepFailed,
      DateTime? currentRepStartTime,
      int totalWorkTimeSeconds,
      Map<String, dynamic> perRepData,
      Uint8List? temporalDataBlob});
}

/// @nodoc
class __$$TrainingSessionEntityImplCopyWithImpl<$Res>
    extends _$TrainingSessionEntityCopyWithImpl<$Res,
        _$TrainingSessionEntityImpl>
    implements _$$TrainingSessionEntityImplCopyWith<$Res> {
  __$$TrainingSessionEntityImplCopyWithImpl(_$TrainingSessionEntityImpl _value,
      $Res Function(_$TrainingSessionEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? deviceId = null,
    Object? startTime = null,
    Object? endTime = freezed,
    Object? status = null,
    Object? dataPoints = null,
    Object? currentValue = null,
    Object? minValue = null,
    Object? maxValue = null,
    Object? leftMaxValue = null,
    Object? rightMaxValue = null,
    Object? leftEffortTotal = null,
    Object? rightEffortTotal = null,
    Object? averageValue = null,
    Object? totalSamples = null,
    Object? currentGestureState = null,
    Object? totalGestureEvents = null,
    Object? gestureEventTimes = null,
    Object? lastGestureTime = freezed,
    Object? currentLeftVoltage = null,
    Object? currentRightVoltage = null,
    Object? hallTriggered = null,
    Object? errorMessage = freezed,
    Object? isTareInProgress = null,
    Object? tareOffset = null,
    Object? leftCurrentSet = null,
    Object? leftCurrentRep = null,
    Object? leftTotalSets = null,
    Object? leftTotalRepsInCurrentSet = null,
    Object? rightCurrentSet = null,
    Object? rightCurrentRep = null,
    Object? rightTotalSets = null,
    Object? rightTotalRepsInCurrentSet = null,
    Object? leftFailedReps = null,
    Object? rightFailedReps = null,
    Object? isCurrentRepFailed = null,
    Object? currentRepStartTime = freezed,
    Object? totalWorkTimeSeconds = null,
    Object? perRepData = null,
    Object? temporalDataBlob = freezed,
  }) {
    return _then(_$TrainingSessionEntityImpl(
      sessionId: null == sessionId
          ? _value.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as String,
      deviceId: null == deviceId
          ? _value.deviceId
          : deviceId // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endTime: freezed == endTime
          ? _value.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as TrainingSessionStatus,
      dataPoints: null == dataPoints
          ? _value._dataPoints
          : dataPoints // ignore: cast_nullable_to_non_nullable
              as List<TrainingDataPointEntity>,
      currentValue: null == currentValue
          ? _value.currentValue
          : currentValue // ignore: cast_nullable_to_non_nullable
              as double,
      minValue: null == minValue
          ? _value.minValue
          : minValue // ignore: cast_nullable_to_non_nullable
              as double,
      maxValue: null == maxValue
          ? _value.maxValue
          : maxValue // ignore: cast_nullable_to_non_nullable
              as double,
      leftMaxValue: null == leftMaxValue
          ? _value.leftMaxValue
          : leftMaxValue // ignore: cast_nullable_to_non_nullable
              as double,
      rightMaxValue: null == rightMaxValue
          ? _value.rightMaxValue
          : rightMaxValue // ignore: cast_nullable_to_non_nullable
              as double,
      leftEffortTotal: null == leftEffortTotal
          ? _value.leftEffortTotal
          : leftEffortTotal // ignore: cast_nullable_to_non_nullable
              as double,
      rightEffortTotal: null == rightEffortTotal
          ? _value.rightEffortTotal
          : rightEffortTotal // ignore: cast_nullable_to_non_nullable
              as double,
      averageValue: null == averageValue
          ? _value.averageValue
          : averageValue // ignore: cast_nullable_to_non_nullable
              as double,
      totalSamples: null == totalSamples
          ? _value.totalSamples
          : totalSamples // ignore: cast_nullable_to_non_nullable
              as int,
      currentGestureState: null == currentGestureState
          ? _value.currentGestureState
          : currentGestureState // ignore: cast_nullable_to_non_nullable
              as int,
      totalGestureEvents: null == totalGestureEvents
          ? _value.totalGestureEvents
          : totalGestureEvents // ignore: cast_nullable_to_non_nullable
              as int,
      gestureEventTimes: null == gestureEventTimes
          ? _value._gestureEventTimes
          : gestureEventTimes // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      lastGestureTime: freezed == lastGestureTime
          ? _value.lastGestureTime
          : lastGestureTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      currentLeftVoltage: null == currentLeftVoltage
          ? _value.currentLeftVoltage
          : currentLeftVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      currentRightVoltage: null == currentRightVoltage
          ? _value.currentRightVoltage
          : currentRightVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      hallTriggered: null == hallTriggered
          ? _value.hallTriggered
          : hallTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      isTareInProgress: null == isTareInProgress
          ? _value.isTareInProgress
          : isTareInProgress // ignore: cast_nullable_to_non_nullable
              as bool,
      tareOffset: null == tareOffset
          ? _value.tareOffset
          : tareOffset // ignore: cast_nullable_to_non_nullable
              as double,
      leftCurrentSet: null == leftCurrentSet
          ? _value.leftCurrentSet
          : leftCurrentSet // ignore: cast_nullable_to_non_nullable
              as int,
      leftCurrentRep: null == leftCurrentRep
          ? _value.leftCurrentRep
          : leftCurrentRep // ignore: cast_nullable_to_non_nullable
              as int,
      leftTotalSets: null == leftTotalSets
          ? _value.leftTotalSets
          : leftTotalSets // ignore: cast_nullable_to_non_nullable
              as int,
      leftTotalRepsInCurrentSet: null == leftTotalRepsInCurrentSet
          ? _value.leftTotalRepsInCurrentSet
          : leftTotalRepsInCurrentSet // ignore: cast_nullable_to_non_nullable
              as int,
      rightCurrentSet: null == rightCurrentSet
          ? _value.rightCurrentSet
          : rightCurrentSet // ignore: cast_nullable_to_non_nullable
              as int,
      rightCurrentRep: null == rightCurrentRep
          ? _value.rightCurrentRep
          : rightCurrentRep // ignore: cast_nullable_to_non_nullable
              as int,
      rightTotalSets: null == rightTotalSets
          ? _value.rightTotalSets
          : rightTotalSets // ignore: cast_nullable_to_non_nullable
              as int,
      rightTotalRepsInCurrentSet: null == rightTotalRepsInCurrentSet
          ? _value.rightTotalRepsInCurrentSet
          : rightTotalRepsInCurrentSet // ignore: cast_nullable_to_non_nullable
              as int,
      leftFailedReps: null == leftFailedReps
          ? _value.leftFailedReps
          : leftFailedReps // ignore: cast_nullable_to_non_nullable
              as int,
      rightFailedReps: null == rightFailedReps
          ? _value.rightFailedReps
          : rightFailedReps // ignore: cast_nullable_to_non_nullable
              as int,
      isCurrentRepFailed: null == isCurrentRepFailed
          ? _value.isCurrentRepFailed
          : isCurrentRepFailed // ignore: cast_nullable_to_non_nullable
              as bool,
      currentRepStartTime: freezed == currentRepStartTime
          ? _value.currentRepStartTime
          : currentRepStartTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      totalWorkTimeSeconds: null == totalWorkTimeSeconds
          ? _value.totalWorkTimeSeconds
          : totalWorkTimeSeconds // ignore: cast_nullable_to_non_nullable
              as int,
      perRepData: null == perRepData
          ? _value._perRepData
          : perRepData // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>,
      temporalDataBlob: freezed == temporalDataBlob
          ? _value.temporalDataBlob
          : temporalDataBlob // ignore: cast_nullable_to_non_nullable
              as Uint8List?,
    ));
  }
}

/// @nodoc

class _$TrainingSessionEntityImpl implements _TrainingSessionEntity {
  const _$TrainingSessionEntityImpl(
      {required this.sessionId,
      required this.deviceId,
      required this.startTime,
      this.endTime,
      this.status = TrainingSessionStatus.idle,
      final List<TrainingDataPointEntity> dataPoints = const [],
      this.currentValue = 0,
      this.minValue = 0,
      this.maxValue = 0,
      this.leftMaxValue = 0,
      this.rightMaxValue = 0,
      this.leftEffortTotal = 0,
      this.rightEffortTotal = 0,
      this.averageValue = 0,
      this.totalSamples = 0,
      this.currentGestureState = 0,
      this.totalGestureEvents = 0,
      final List<DateTime> gestureEventTimes = const [],
      this.lastGestureTime,
      this.currentLeftVoltage = 1.5,
      this.currentRightVoltage = 1.5,
      this.hallTriggered = false,
      this.errorMessage,
      this.isTareInProgress = false,
      this.tareOffset = 0.0,
      this.leftCurrentSet = 1,
      this.leftCurrentRep = 1,
      this.leftTotalSets = 0,
      this.leftTotalRepsInCurrentSet = 0,
      this.rightCurrentSet = 1,
      this.rightCurrentRep = 1,
      this.rightTotalSets = 0,
      this.rightTotalRepsInCurrentSet = 0,
      this.leftFailedReps = 0,
      this.rightFailedReps = 0,
      this.isCurrentRepFailed = false,
      this.currentRepStartTime,
      this.totalWorkTimeSeconds = 0,
      final Map<String, dynamic> perRepData = const {},
      this.temporalDataBlob})
      : _dataPoints = dataPoints,
        _gestureEventTimes = gestureEventTimes,
        _perRepData = perRepData;

  @override
  final String sessionId;
  @override
  final String deviceId;
  @override
  final DateTime startTime;
  @override
  final DateTime? endTime;
  @override
  @JsonKey()
  final TrainingSessionStatus status;
  final List<TrainingDataPointEntity> _dataPoints;
  @override
  @JsonKey()
  List<TrainingDataPointEntity> get dataPoints {
    if (_dataPoints is EqualUnmodifiableListView) return _dataPoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_dataPoints);
  }

  @override
  @JsonKey()
  final double currentValue;
  @override
  @JsonKey()
  final double minValue;
  @override
  @JsonKey()
  final double maxValue;
  @override
  @JsonKey()
  final double leftMaxValue;
  @override
  @JsonKey()
  final double rightMaxValue;
  @override
  @JsonKey()
  final double leftEffortTotal;
  @override
  @JsonKey()
  final double rightEffortTotal;
  @override
  @JsonKey()
  final double averageValue;
  @override
  @JsonKey()
  final int totalSamples;
  @override
  @JsonKey()
  final int currentGestureState;
  @override
  @JsonKey()
  final int totalGestureEvents;
  final List<DateTime> _gestureEventTimes;
  @override
  @JsonKey()
  List<DateTime> get gestureEventTimes {
    if (_gestureEventTimes is EqualUnmodifiableListView)
      return _gestureEventTimes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_gestureEventTimes);
  }

  @override
  final DateTime? lastGestureTime;
  @override
  @JsonKey()
  final double currentLeftVoltage;
  @override
  @JsonKey()
  final double currentRightVoltage;
  @override
  @JsonKey()
  final bool hallTriggered;
  @override
  final String? errorMessage;
// Tare functionality tracking
  @override
  @JsonKey()
  final bool isTareInProgress;
  @override
  @JsonKey()
  final double tareOffset;
// Endurance session progress tracking - separate for each hand
  @override
  @JsonKey()
  final int leftCurrentSet;
  @override
  @JsonKey()
  final int leftCurrentRep;
  @override
  @JsonKey()
  final int leftTotalSets;
  @override
  @JsonKey()
  final int leftTotalRepsInCurrentSet;
  @override
  @JsonKey()
  final int rightCurrentSet;
  @override
  @JsonKey()
  final int rightCurrentRep;
  @override
  @JsonKey()
  final int rightTotalSets;
  @override
  @JsonKey()
  final int rightTotalRepsInCurrentSet;
// Failed rep tracking
  @override
  @JsonKey()
  final int leftFailedReps;
  @override
  @JsonKey()
  final int rightFailedReps;
  @override
  @JsonKey()
  final bool isCurrentRepFailed;
// Timing tracking for current rep
  @override
  final DateTime? currentRepStartTime;
  @override
  @JsonKey()
  final int totalWorkTimeSeconds;
// Per-rep data collection
  final Map<String, dynamic> _perRepData;
// Per-rep data collection
  @override
  @JsonKey()
  Map<String, dynamic> get perRepData {
    if (_perRepData is EqualUnmodifiableMapView) return _perRepData;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(_perRepData);
  }

// Temporal data blob for high-frequency data
  @override
  final Uint8List? temporalDataBlob;

  @override
  String toString() {
    return 'TrainingSessionEntity(sessionId: $sessionId, deviceId: $deviceId, startTime: $startTime, endTime: $endTime, status: $status, dataPoints: $dataPoints, currentValue: $currentValue, minValue: $minValue, maxValue: $maxValue, leftMaxValue: $leftMaxValue, rightMaxValue: $rightMaxValue, leftEffortTotal: $leftEffortTotal, rightEffortTotal: $rightEffortTotal, averageValue: $averageValue, totalSamples: $totalSamples, currentGestureState: $currentGestureState, totalGestureEvents: $totalGestureEvents, gestureEventTimes: $gestureEventTimes, lastGestureTime: $lastGestureTime, currentLeftVoltage: $currentLeftVoltage, currentRightVoltage: $currentRightVoltage, hallTriggered: $hallTriggered, errorMessage: $errorMessage, isTareInProgress: $isTareInProgress, tareOffset: $tareOffset, leftCurrentSet: $leftCurrentSet, leftCurrentRep: $leftCurrentRep, leftTotalSets: $leftTotalSets, leftTotalRepsInCurrentSet: $leftTotalRepsInCurrentSet, rightCurrentSet: $rightCurrentSet, rightCurrentRep: $rightCurrentRep, rightTotalSets: $rightTotalSets, rightTotalRepsInCurrentSet: $rightTotalRepsInCurrentSet, leftFailedReps: $leftFailedReps, rightFailedReps: $rightFailedReps, isCurrentRepFailed: $isCurrentRepFailed, currentRepStartTime: $currentRepStartTime, totalWorkTimeSeconds: $totalWorkTimeSeconds, perRepData: $perRepData, temporalDataBlob: $temporalDataBlob)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingSessionEntityImpl &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality()
                .equals(other._dataPoints, _dataPoints) &&
            (identical(other.currentValue, currentValue) ||
                other.currentValue == currentValue) &&
            (identical(other.minValue, minValue) ||
                other.minValue == minValue) &&
            (identical(other.maxValue, maxValue) ||
                other.maxValue == maxValue) &&
            (identical(other.leftMaxValue, leftMaxValue) ||
                other.leftMaxValue == leftMaxValue) &&
            (identical(other.rightMaxValue, rightMaxValue) ||
                other.rightMaxValue == rightMaxValue) &&
            (identical(other.leftEffortTotal, leftEffortTotal) ||
                other.leftEffortTotal == leftEffortTotal) &&
            (identical(other.rightEffortTotal, rightEffortTotal) ||
                other.rightEffortTotal == rightEffortTotal) &&
            (identical(other.averageValue, averageValue) ||
                other.averageValue == averageValue) &&
            (identical(other.totalSamples, totalSamples) ||
                other.totalSamples == totalSamples) &&
            (identical(other.currentGestureState, currentGestureState) ||
                other.currentGestureState == currentGestureState) &&
            (identical(other.totalGestureEvents, totalGestureEvents) ||
                other.totalGestureEvents == totalGestureEvents) &&
            const DeepCollectionEquality()
                .equals(other._gestureEventTimes, _gestureEventTimes) &&
            (identical(other.lastGestureTime, lastGestureTime) ||
                other.lastGestureTime == lastGestureTime) &&
            (identical(other.currentLeftVoltage, currentLeftVoltage) ||
                other.currentLeftVoltage == currentLeftVoltage) &&
            (identical(other.currentRightVoltage, currentRightVoltage) ||
                other.currentRightVoltage == currentRightVoltage) &&
            (identical(other.hallTriggered, hallTriggered) ||
                other.hallTriggered == hallTriggered) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.isTareInProgress, isTareInProgress) ||
                other.isTareInProgress == isTareInProgress) &&
            (identical(other.tareOffset, tareOffset) ||
                other.tareOffset == tareOffset) &&
            (identical(other.leftCurrentSet, leftCurrentSet) ||
                other.leftCurrentSet == leftCurrentSet) &&
            (identical(other.leftCurrentRep, leftCurrentRep) ||
                other.leftCurrentRep == leftCurrentRep) &&
            (identical(other.leftTotalSets, leftTotalSets) ||
                other.leftTotalSets == leftTotalSets) &&
            (identical(other.leftTotalRepsInCurrentSet, leftTotalRepsInCurrentSet) ||
                other.leftTotalRepsInCurrentSet == leftTotalRepsInCurrentSet) &&
            (identical(other.rightCurrentSet, rightCurrentSet) ||
                other.rightCurrentSet == rightCurrentSet) &&
            (identical(other.rightCurrentRep, rightCurrentRep) ||
                other.rightCurrentRep == rightCurrentRep) &&
            (identical(other.rightTotalSets, rightTotalSets) ||
                other.rightTotalSets == rightTotalSets) &&
            (identical(other.rightTotalRepsInCurrentSet, rightTotalRepsInCurrentSet) ||
                other.rightTotalRepsInCurrentSet ==
                    rightTotalRepsInCurrentSet) &&
            (identical(other.leftFailedReps, leftFailedReps) ||
                other.leftFailedReps == leftFailedReps) &&
            (identical(other.rightFailedReps, rightFailedReps) ||
                other.rightFailedReps == rightFailedReps) &&
            (identical(other.isCurrentRepFailed, isCurrentRepFailed) ||
                other.isCurrentRepFailed == isCurrentRepFailed) &&
            (identical(other.currentRepStartTime, currentRepStartTime) ||
                other.currentRepStartTime == currentRepStartTime) &&
            (identical(other.totalWorkTimeSeconds, totalWorkTimeSeconds) ||
                other.totalWorkTimeSeconds == totalWorkTimeSeconds) &&
            const DeepCollectionEquality()
                .equals(other._perRepData, _perRepData) &&
            const DeepCollectionEquality()
                .equals(other.temporalDataBlob, temporalDataBlob));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        sessionId,
        deviceId,
        startTime,
        endTime,
        status,
        const DeepCollectionEquality().hash(_dataPoints),
        currentValue,
        minValue,
        maxValue,
        leftMaxValue,
        rightMaxValue,
        leftEffortTotal,
        rightEffortTotal,
        averageValue,
        totalSamples,
        currentGestureState,
        totalGestureEvents,
        const DeepCollectionEquality().hash(_gestureEventTimes),
        lastGestureTime,
        currentLeftVoltage,
        currentRightVoltage,
        hallTriggered,
        errorMessage,
        isTareInProgress,
        tareOffset,
        leftCurrentSet,
        leftCurrentRep,
        leftTotalSets,
        leftTotalRepsInCurrentSet,
        rightCurrentSet,
        rightCurrentRep,
        rightTotalSets,
        rightTotalRepsInCurrentSet,
        leftFailedReps,
        rightFailedReps,
        isCurrentRepFailed,
        currentRepStartTime,
        totalWorkTimeSeconds,
        const DeepCollectionEquality().hash(_perRepData),
        const DeepCollectionEquality().hash(temporalDataBlob)
      ]);

  /// Create a copy of TrainingSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingSessionEntityImplCopyWith<_$TrainingSessionEntityImpl>
      get copyWith => __$$TrainingSessionEntityImplCopyWithImpl<
          _$TrainingSessionEntityImpl>(this, _$identity);
}

abstract class _TrainingSessionEntity implements TrainingSessionEntity {
  const factory _TrainingSessionEntity(
      {required final String sessionId,
      required final String deviceId,
      required final DateTime startTime,
      final DateTime? endTime,
      final TrainingSessionStatus status,
      final List<TrainingDataPointEntity> dataPoints,
      final double currentValue,
      final double minValue,
      final double maxValue,
      final double leftMaxValue,
      final double rightMaxValue,
      final double leftEffortTotal,
      final double rightEffortTotal,
      final double averageValue,
      final int totalSamples,
      final int currentGestureState,
      final int totalGestureEvents,
      final List<DateTime> gestureEventTimes,
      final DateTime? lastGestureTime,
      final double currentLeftVoltage,
      final double currentRightVoltage,
      final bool hallTriggered,
      final String? errorMessage,
      final bool isTareInProgress,
      final double tareOffset,
      final int leftCurrentSet,
      final int leftCurrentRep,
      final int leftTotalSets,
      final int leftTotalRepsInCurrentSet,
      final int rightCurrentSet,
      final int rightCurrentRep,
      final int rightTotalSets,
      final int rightTotalRepsInCurrentSet,
      final int leftFailedReps,
      final int rightFailedReps,
      final bool isCurrentRepFailed,
      final DateTime? currentRepStartTime,
      final int totalWorkTimeSeconds,
      final Map<String, dynamic> perRepData,
      final Uint8List? temporalDataBlob}) = _$TrainingSessionEntityImpl;

  @override
  String get sessionId;
  @override
  String get deviceId;
  @override
  DateTime get startTime;
  @override
  DateTime? get endTime;
  @override
  TrainingSessionStatus get status;
  @override
  List<TrainingDataPointEntity> get dataPoints;
  @override
  double get currentValue;
  @override
  double get minValue;
  @override
  double get maxValue;
  @override
  double get leftMaxValue;
  @override
  double get rightMaxValue;
  @override
  double get leftEffortTotal;
  @override
  double get rightEffortTotal;
  @override
  double get averageValue;
  @override
  int get totalSamples;
  @override
  int get currentGestureState;
  @override
  int get totalGestureEvents;
  @override
  List<DateTime> get gestureEventTimes;
  @override
  DateTime? get lastGestureTime;
  @override
  double get currentLeftVoltage;
  @override
  double get currentRightVoltage;
  @override
  bool get hallTriggered;
  @override
  String? get errorMessage; // Tare functionality tracking
  @override
  bool get isTareInProgress;
  @override
  double
      get tareOffset; // Endurance session progress tracking - separate for each hand
  @override
  int get leftCurrentSet;
  @override
  int get leftCurrentRep;
  @override
  int get leftTotalSets;
  @override
  int get leftTotalRepsInCurrentSet;
  @override
  int get rightCurrentSet;
  @override
  int get rightCurrentRep;
  @override
  int get rightTotalSets;
  @override
  int get rightTotalRepsInCurrentSet; // Failed rep tracking
  @override
  int get leftFailedReps;
  @override
  int get rightFailedReps;
  @override
  bool get isCurrentRepFailed; // Timing tracking for current rep
  @override
  DateTime? get currentRepStartTime;
  @override
  int get totalWorkTimeSeconds; // Per-rep data collection
  @override
  Map<String, dynamic>
      get perRepData; // Temporal data blob for high-frequency data
  @override
  Uint8List? get temporalDataBlob;

  /// Create a copy of TrainingSessionEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingSessionEntityImplCopyWith<_$TrainingSessionEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TrainingDataPointEntity {
  double get value => throw _privateConstructorUsedError;
  DateTime get timestamp => throw _privateConstructorUsedError;
  int get sequenceNumber => throw _privateConstructorUsedError;
  int get gestureState => throw _privateConstructorUsedError;
  double get leftVoltage => throw _privateConstructorUsedError;
  double get rightVoltage => throw _privateConstructorUsedError;
  bool get hallTriggered => throw _privateConstructorUsedError;

  /// Create a copy of TrainingDataPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingDataPointEntityCopyWith<TrainingDataPointEntity> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingDataPointEntityCopyWith<$Res> {
  factory $TrainingDataPointEntityCopyWith(TrainingDataPointEntity value,
          $Res Function(TrainingDataPointEntity) then) =
      _$TrainingDataPointEntityCopyWithImpl<$Res, TrainingDataPointEntity>;
  @useResult
  $Res call(
      {double value,
      DateTime timestamp,
      int sequenceNumber,
      int gestureState,
      double leftVoltage,
      double rightVoltage,
      bool hallTriggered});
}

/// @nodoc
class _$TrainingDataPointEntityCopyWithImpl<$Res,
        $Val extends TrainingDataPointEntity>
    implements $TrainingDataPointEntityCopyWith<$Res> {
  _$TrainingDataPointEntityCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingDataPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? timestamp = null,
    Object? sequenceNumber = null,
    Object? gestureState = null,
    Object? leftVoltage = null,
    Object? rightVoltage = null,
    Object? hallTriggered = null,
  }) {
    return _then(_value.copyWith(
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      sequenceNumber: null == sequenceNumber
          ? _value.sequenceNumber
          : sequenceNumber // ignore: cast_nullable_to_non_nullable
              as int,
      gestureState: null == gestureState
          ? _value.gestureState
          : gestureState // ignore: cast_nullable_to_non_nullable
              as int,
      leftVoltage: null == leftVoltage
          ? _value.leftVoltage
          : leftVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      rightVoltage: null == rightVoltage
          ? _value.rightVoltage
          : rightVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      hallTriggered: null == hallTriggered
          ? _value.hallTriggered
          : hallTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingDataPointEntityImplCopyWith<$Res>
    implements $TrainingDataPointEntityCopyWith<$Res> {
  factory _$$TrainingDataPointEntityImplCopyWith(
          _$TrainingDataPointEntityImpl value,
          $Res Function(_$TrainingDataPointEntityImpl) then) =
      __$$TrainingDataPointEntityImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double value,
      DateTime timestamp,
      int sequenceNumber,
      int gestureState,
      double leftVoltage,
      double rightVoltage,
      bool hallTriggered});
}

/// @nodoc
class __$$TrainingDataPointEntityImplCopyWithImpl<$Res>
    extends _$TrainingDataPointEntityCopyWithImpl<$Res,
        _$TrainingDataPointEntityImpl>
    implements _$$TrainingDataPointEntityImplCopyWith<$Res> {
  __$$TrainingDataPointEntityImplCopyWithImpl(
      _$TrainingDataPointEntityImpl _value,
      $Res Function(_$TrainingDataPointEntityImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingDataPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = null,
    Object? timestamp = null,
    Object? sequenceNumber = null,
    Object? gestureState = null,
    Object? leftVoltage = null,
    Object? rightVoltage = null,
    Object? hallTriggered = null,
  }) {
    return _then(_$TrainingDataPointEntityImpl(
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      sequenceNumber: null == sequenceNumber
          ? _value.sequenceNumber
          : sequenceNumber // ignore: cast_nullable_to_non_nullable
              as int,
      gestureState: null == gestureState
          ? _value.gestureState
          : gestureState // ignore: cast_nullable_to_non_nullable
              as int,
      leftVoltage: null == leftVoltage
          ? _value.leftVoltage
          : leftVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      rightVoltage: null == rightVoltage
          ? _value.rightVoltage
          : rightVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      hallTriggered: null == hallTriggered
          ? _value.hallTriggered
          : hallTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$TrainingDataPointEntityImpl implements _TrainingDataPointEntity {
  const _$TrainingDataPointEntityImpl(
      {required this.value,
      required this.timestamp,
      required this.sequenceNumber,
      this.gestureState = 0,
      this.leftVoltage = 1.5,
      this.rightVoltage = 1.5,
      this.hallTriggered = false});

  @override
  final double value;
  @override
  final DateTime timestamp;
  @override
  final int sequenceNumber;
  @override
  @JsonKey()
  final int gestureState;
  @override
  @JsonKey()
  final double leftVoltage;
  @override
  @JsonKey()
  final double rightVoltage;
  @override
  @JsonKey()
  final bool hallTriggered;

  @override
  String toString() {
    return 'TrainingDataPointEntity(value: $value, timestamp: $timestamp, sequenceNumber: $sequenceNumber, gestureState: $gestureState, leftVoltage: $leftVoltage, rightVoltage: $rightVoltage, hallTriggered: $hallTriggered)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingDataPointEntityImpl &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.sequenceNumber, sequenceNumber) ||
                other.sequenceNumber == sequenceNumber) &&
            (identical(other.gestureState, gestureState) ||
                other.gestureState == gestureState) &&
            (identical(other.leftVoltage, leftVoltage) ||
                other.leftVoltage == leftVoltage) &&
            (identical(other.rightVoltage, rightVoltage) ||
                other.rightVoltage == rightVoltage) &&
            (identical(other.hallTriggered, hallTriggered) ||
                other.hallTriggered == hallTriggered));
  }

  @override
  int get hashCode => Object.hash(runtimeType, value, timestamp, sequenceNumber,
      gestureState, leftVoltage, rightVoltage, hallTriggered);

  /// Create a copy of TrainingDataPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingDataPointEntityImplCopyWith<_$TrainingDataPointEntityImpl>
      get copyWith => __$$TrainingDataPointEntityImplCopyWithImpl<
          _$TrainingDataPointEntityImpl>(this, _$identity);
}

abstract class _TrainingDataPointEntity implements TrainingDataPointEntity {
  const factory _TrainingDataPointEntity(
      {required final double value,
      required final DateTime timestamp,
      required final int sequenceNumber,
      final int gestureState,
      final double leftVoltage,
      final double rightVoltage,
      final bool hallTriggered}) = _$TrainingDataPointEntityImpl;

  @override
  double get value;
  @override
  DateTime get timestamp;
  @override
  int get sequenceNumber;
  @override
  int get gestureState;
  @override
  double get leftVoltage;
  @override
  double get rightVoltage;
  @override
  bool get hallTriggered;

  /// Create a copy of TrainingDataPointEntity
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingDataPointEntityImplCopyWith<_$TrainingDataPointEntityImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TrainingModeState {
  bool get isTrainingActive => throw _privateConstructorUsedError;
  bool get isConnected => throw _privateConstructorUsedError;
  bool get isStarting => throw _privateConstructorUsedError;
  bool get isStopping => throw _privateConstructorUsedError;
  bool get hasCharacteristics => throw _privateConstructorUsedError;
  TrainingSessionEntity? get currentSession =>
      throw _privateConstructorUsedError;
  TrainingSessionEntity? get unsavedSession =>
      throw _privateConstructorUsedError; // Completed session awaiting save/discard decision
  List<double> get recentDataBuffer => throw _privateConstructorUsedError;
  int get lastGestureState => throw _privateConstructorUsedError;
  int get currentGestureState => throw _privateConstructorUsedError;
  List<DateTime> get recentGestureEvents => throw _privateConstructorUsedError;
  int get currentHallSensorState => throw _privateConstructorUsedError;
  HandSelection get selectedHand => throw _privateConstructorUsedError;
  String get trainingType => throw _privateConstructorUsedError;
  bool get isAutoSwitchingEnabled => throw _privateConstructorUsedError;
  double get currentLeftVoltage => throw _privateConstructorUsedError;
  double get currentRightVoltage => throw _privateConstructorUsedError;
  bool get hallTriggered => throw _privateConstructorUsedError;
  bool get enduranceTrainingCompleted => throw _privateConstructorUsedError;
  bool get isSkipInProgress => throw _privateConstructorUsedError;
  bool get skipRepTriggered => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;
  DateTime? get lastDataReceived =>
      throw _privateConstructorUsedError; // Background pause/resume state for max pull training
  bool get isBackgroundPaused => throw _privateConstructorUsedError;
  int? get pausedDataIndex => throw _privateConstructorUsedError;
  DateTime? get backgroundTime =>
      throw _privateConstructorUsedError; // Enhanced endurance pause state fields
  String? get pausedEndurancePhase =>
      throw _privateConstructorUsedError; // 'pull', 'down', 'rest'
  int? get pausedRemainingHoldTime =>
      throw _privateConstructorUsedError; // Hold timer remaining seconds
  int? get pausedRemainingRestTime =>
      throw _privateConstructorUsedError; // Rest timer remaining seconds
  bool? get pausedIsInHoldPhase =>
      throw _privateConstructorUsedError; // Hold phase active flag
  bool? get pausedIsInRestPhase =>
      throw _privateConstructorUsedError; // Rest phase active flag
  String? get pausedRestType =>
      throw _privateConstructorUsedError; // 'betweenReps', 'betweenSets', 'none'
  bool? get pausedIsShowingDown =>
      throw _privateConstructorUsedError; // DOWN state flag
  bool? get pausedIsPostRestDown =>
      throw _privateConstructorUsedError; // Post-rest DOWN flag
  bool? get pausedIsFailedDown =>
      throw _privateConstructorUsedError; // Failed DOWN flag
  bool? get pausedShouldShowInitialPull =>
      throw _privateConstructorUsedError; // Initial PULL flag
  bool? get pausedRepStartTriggered =>
      throw _privateConstructorUsedError; // Rep start trigger flag
  Map<String, dynamic>? get pausedAnimationState =>
      throw _privateConstructorUsedError; // Animation service state
// Lazy session creation fields (for max_pull and playground)
  String? get lazySessionDeviceId =>
      throw _privateConstructorUsedError; // Device ID for lazy session creation
  String? get lazySessionCorrelationId => throw _privateConstructorUsedError;

  /// Create a copy of TrainingModeState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingModeStateCopyWith<TrainingModeState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingModeStateCopyWith<$Res> {
  factory $TrainingModeStateCopyWith(
          TrainingModeState value, $Res Function(TrainingModeState) then) =
      _$TrainingModeStateCopyWithImpl<$Res, TrainingModeState>;
  @useResult
  $Res call(
      {bool isTrainingActive,
      bool isConnected,
      bool isStarting,
      bool isStopping,
      bool hasCharacteristics,
      TrainingSessionEntity? currentSession,
      TrainingSessionEntity? unsavedSession,
      List<double> recentDataBuffer,
      int lastGestureState,
      int currentGestureState,
      List<DateTime> recentGestureEvents,
      int currentHallSensorState,
      HandSelection selectedHand,
      String trainingType,
      bool isAutoSwitchingEnabled,
      double currentLeftVoltage,
      double currentRightVoltage,
      bool hallTriggered,
      bool enduranceTrainingCompleted,
      bool isSkipInProgress,
      bool skipRepTriggered,
      String? errorMessage,
      DateTime? lastDataReceived,
      bool isBackgroundPaused,
      int? pausedDataIndex,
      DateTime? backgroundTime,
      String? pausedEndurancePhase,
      int? pausedRemainingHoldTime,
      int? pausedRemainingRestTime,
      bool? pausedIsInHoldPhase,
      bool? pausedIsInRestPhase,
      String? pausedRestType,
      bool? pausedIsShowingDown,
      bool? pausedIsPostRestDown,
      bool? pausedIsFailedDown,
      bool? pausedShouldShowInitialPull,
      bool? pausedRepStartTriggered,
      Map<String, dynamic>? pausedAnimationState,
      String? lazySessionDeviceId,
      String? lazySessionCorrelationId});

  $TrainingSessionEntityCopyWith<$Res>? get currentSession;
  $TrainingSessionEntityCopyWith<$Res>? get unsavedSession;
}

/// @nodoc
class _$TrainingModeStateCopyWithImpl<$Res, $Val extends TrainingModeState>
    implements $TrainingModeStateCopyWith<$Res> {
  _$TrainingModeStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingModeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isTrainingActive = null,
    Object? isConnected = null,
    Object? isStarting = null,
    Object? isStopping = null,
    Object? hasCharacteristics = null,
    Object? currentSession = freezed,
    Object? unsavedSession = freezed,
    Object? recentDataBuffer = null,
    Object? lastGestureState = null,
    Object? currentGestureState = null,
    Object? recentGestureEvents = null,
    Object? currentHallSensorState = null,
    Object? selectedHand = null,
    Object? trainingType = null,
    Object? isAutoSwitchingEnabled = null,
    Object? currentLeftVoltage = null,
    Object? currentRightVoltage = null,
    Object? hallTriggered = null,
    Object? enduranceTrainingCompleted = null,
    Object? isSkipInProgress = null,
    Object? skipRepTriggered = null,
    Object? errorMessage = freezed,
    Object? lastDataReceived = freezed,
    Object? isBackgroundPaused = null,
    Object? pausedDataIndex = freezed,
    Object? backgroundTime = freezed,
    Object? pausedEndurancePhase = freezed,
    Object? pausedRemainingHoldTime = freezed,
    Object? pausedRemainingRestTime = freezed,
    Object? pausedIsInHoldPhase = freezed,
    Object? pausedIsInRestPhase = freezed,
    Object? pausedRestType = freezed,
    Object? pausedIsShowingDown = freezed,
    Object? pausedIsPostRestDown = freezed,
    Object? pausedIsFailedDown = freezed,
    Object? pausedShouldShowInitialPull = freezed,
    Object? pausedRepStartTriggered = freezed,
    Object? pausedAnimationState = freezed,
    Object? lazySessionDeviceId = freezed,
    Object? lazySessionCorrelationId = freezed,
  }) {
    return _then(_value.copyWith(
      isTrainingActive: null == isTrainingActive
          ? _value.isTrainingActive
          : isTrainingActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isConnected: null == isConnected
          ? _value.isConnected
          : isConnected // ignore: cast_nullable_to_non_nullable
              as bool,
      isStarting: null == isStarting
          ? _value.isStarting
          : isStarting // ignore: cast_nullable_to_non_nullable
              as bool,
      isStopping: null == isStopping
          ? _value.isStopping
          : isStopping // ignore: cast_nullable_to_non_nullable
              as bool,
      hasCharacteristics: null == hasCharacteristics
          ? _value.hasCharacteristics
          : hasCharacteristics // ignore: cast_nullable_to_non_nullable
              as bool,
      currentSession: freezed == currentSession
          ? _value.currentSession
          : currentSession // ignore: cast_nullable_to_non_nullable
              as TrainingSessionEntity?,
      unsavedSession: freezed == unsavedSession
          ? _value.unsavedSession
          : unsavedSession // ignore: cast_nullable_to_non_nullable
              as TrainingSessionEntity?,
      recentDataBuffer: null == recentDataBuffer
          ? _value.recentDataBuffer
          : recentDataBuffer // ignore: cast_nullable_to_non_nullable
              as List<double>,
      lastGestureState: null == lastGestureState
          ? _value.lastGestureState
          : lastGestureState // ignore: cast_nullable_to_non_nullable
              as int,
      currentGestureState: null == currentGestureState
          ? _value.currentGestureState
          : currentGestureState // ignore: cast_nullable_to_non_nullable
              as int,
      recentGestureEvents: null == recentGestureEvents
          ? _value.recentGestureEvents
          : recentGestureEvents // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      currentHallSensorState: null == currentHallSensorState
          ? _value.currentHallSensorState
          : currentHallSensorState // ignore: cast_nullable_to_non_nullable
              as int,
      selectedHand: null == selectedHand
          ? _value.selectedHand
          : selectedHand // ignore: cast_nullable_to_non_nullable
              as HandSelection,
      trainingType: null == trainingType
          ? _value.trainingType
          : trainingType // ignore: cast_nullable_to_non_nullable
              as String,
      isAutoSwitchingEnabled: null == isAutoSwitchingEnabled
          ? _value.isAutoSwitchingEnabled
          : isAutoSwitchingEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      currentLeftVoltage: null == currentLeftVoltage
          ? _value.currentLeftVoltage
          : currentLeftVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      currentRightVoltage: null == currentRightVoltage
          ? _value.currentRightVoltage
          : currentRightVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      hallTriggered: null == hallTriggered
          ? _value.hallTriggered
          : hallTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
      enduranceTrainingCompleted: null == enduranceTrainingCompleted
          ? _value.enduranceTrainingCompleted
          : enduranceTrainingCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      isSkipInProgress: null == isSkipInProgress
          ? _value.isSkipInProgress
          : isSkipInProgress // ignore: cast_nullable_to_non_nullable
              as bool,
      skipRepTriggered: null == skipRepTriggered
          ? _value.skipRepTriggered
          : skipRepTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      lastDataReceived: freezed == lastDataReceived
          ? _value.lastDataReceived
          : lastDataReceived // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isBackgroundPaused: null == isBackgroundPaused
          ? _value.isBackgroundPaused
          : isBackgroundPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      pausedDataIndex: freezed == pausedDataIndex
          ? _value.pausedDataIndex
          : pausedDataIndex // ignore: cast_nullable_to_non_nullable
              as int?,
      backgroundTime: freezed == backgroundTime
          ? _value.backgroundTime
          : backgroundTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      pausedEndurancePhase: freezed == pausedEndurancePhase
          ? _value.pausedEndurancePhase
          : pausedEndurancePhase // ignore: cast_nullable_to_non_nullable
              as String?,
      pausedRemainingHoldTime: freezed == pausedRemainingHoldTime
          ? _value.pausedRemainingHoldTime
          : pausedRemainingHoldTime // ignore: cast_nullable_to_non_nullable
              as int?,
      pausedRemainingRestTime: freezed == pausedRemainingRestTime
          ? _value.pausedRemainingRestTime
          : pausedRemainingRestTime // ignore: cast_nullable_to_non_nullable
              as int?,
      pausedIsInHoldPhase: freezed == pausedIsInHoldPhase
          ? _value.pausedIsInHoldPhase
          : pausedIsInHoldPhase // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedIsInRestPhase: freezed == pausedIsInRestPhase
          ? _value.pausedIsInRestPhase
          : pausedIsInRestPhase // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedRestType: freezed == pausedRestType
          ? _value.pausedRestType
          : pausedRestType // ignore: cast_nullable_to_non_nullable
              as String?,
      pausedIsShowingDown: freezed == pausedIsShowingDown
          ? _value.pausedIsShowingDown
          : pausedIsShowingDown // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedIsPostRestDown: freezed == pausedIsPostRestDown
          ? _value.pausedIsPostRestDown
          : pausedIsPostRestDown // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedIsFailedDown: freezed == pausedIsFailedDown
          ? _value.pausedIsFailedDown
          : pausedIsFailedDown // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedShouldShowInitialPull: freezed == pausedShouldShowInitialPull
          ? _value.pausedShouldShowInitialPull
          : pausedShouldShowInitialPull // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedRepStartTriggered: freezed == pausedRepStartTriggered
          ? _value.pausedRepStartTriggered
          : pausedRepStartTriggered // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedAnimationState: freezed == pausedAnimationState
          ? _value.pausedAnimationState
          : pausedAnimationState // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      lazySessionDeviceId: freezed == lazySessionDeviceId
          ? _value.lazySessionDeviceId
          : lazySessionDeviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      lazySessionCorrelationId: freezed == lazySessionCorrelationId
          ? _value.lazySessionCorrelationId
          : lazySessionCorrelationId // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }

  /// Create a copy of TrainingModeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrainingSessionEntityCopyWith<$Res>? get currentSession {
    if (_value.currentSession == null) {
      return null;
    }

    return $TrainingSessionEntityCopyWith<$Res>(_value.currentSession!,
        (value) {
      return _then(_value.copyWith(currentSession: value) as $Val);
    });
  }

  /// Create a copy of TrainingModeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TrainingSessionEntityCopyWith<$Res>? get unsavedSession {
    if (_value.unsavedSession == null) {
      return null;
    }

    return $TrainingSessionEntityCopyWith<$Res>(_value.unsavedSession!,
        (value) {
      return _then(_value.copyWith(unsavedSession: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TrainingModeStateImplCopyWith<$Res>
    implements $TrainingModeStateCopyWith<$Res> {
  factory _$$TrainingModeStateImplCopyWith(_$TrainingModeStateImpl value,
          $Res Function(_$TrainingModeStateImpl) then) =
      __$$TrainingModeStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isTrainingActive,
      bool isConnected,
      bool isStarting,
      bool isStopping,
      bool hasCharacteristics,
      TrainingSessionEntity? currentSession,
      TrainingSessionEntity? unsavedSession,
      List<double> recentDataBuffer,
      int lastGestureState,
      int currentGestureState,
      List<DateTime> recentGestureEvents,
      int currentHallSensorState,
      HandSelection selectedHand,
      String trainingType,
      bool isAutoSwitchingEnabled,
      double currentLeftVoltage,
      double currentRightVoltage,
      bool hallTriggered,
      bool enduranceTrainingCompleted,
      bool isSkipInProgress,
      bool skipRepTriggered,
      String? errorMessage,
      DateTime? lastDataReceived,
      bool isBackgroundPaused,
      int? pausedDataIndex,
      DateTime? backgroundTime,
      String? pausedEndurancePhase,
      int? pausedRemainingHoldTime,
      int? pausedRemainingRestTime,
      bool? pausedIsInHoldPhase,
      bool? pausedIsInRestPhase,
      String? pausedRestType,
      bool? pausedIsShowingDown,
      bool? pausedIsPostRestDown,
      bool? pausedIsFailedDown,
      bool? pausedShouldShowInitialPull,
      bool? pausedRepStartTriggered,
      Map<String, dynamic>? pausedAnimationState,
      String? lazySessionDeviceId,
      String? lazySessionCorrelationId});

  @override
  $TrainingSessionEntityCopyWith<$Res>? get currentSession;
  @override
  $TrainingSessionEntityCopyWith<$Res>? get unsavedSession;
}

/// @nodoc
class __$$TrainingModeStateImplCopyWithImpl<$Res>
    extends _$TrainingModeStateCopyWithImpl<$Res, _$TrainingModeStateImpl>
    implements _$$TrainingModeStateImplCopyWith<$Res> {
  __$$TrainingModeStateImplCopyWithImpl(_$TrainingModeStateImpl _value,
      $Res Function(_$TrainingModeStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingModeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isTrainingActive = null,
    Object? isConnected = null,
    Object? isStarting = null,
    Object? isStopping = null,
    Object? hasCharacteristics = null,
    Object? currentSession = freezed,
    Object? unsavedSession = freezed,
    Object? recentDataBuffer = null,
    Object? lastGestureState = null,
    Object? currentGestureState = null,
    Object? recentGestureEvents = null,
    Object? currentHallSensorState = null,
    Object? selectedHand = null,
    Object? trainingType = null,
    Object? isAutoSwitchingEnabled = null,
    Object? currentLeftVoltage = null,
    Object? currentRightVoltage = null,
    Object? hallTriggered = null,
    Object? enduranceTrainingCompleted = null,
    Object? isSkipInProgress = null,
    Object? skipRepTriggered = null,
    Object? errorMessage = freezed,
    Object? lastDataReceived = freezed,
    Object? isBackgroundPaused = null,
    Object? pausedDataIndex = freezed,
    Object? backgroundTime = freezed,
    Object? pausedEndurancePhase = freezed,
    Object? pausedRemainingHoldTime = freezed,
    Object? pausedRemainingRestTime = freezed,
    Object? pausedIsInHoldPhase = freezed,
    Object? pausedIsInRestPhase = freezed,
    Object? pausedRestType = freezed,
    Object? pausedIsShowingDown = freezed,
    Object? pausedIsPostRestDown = freezed,
    Object? pausedIsFailedDown = freezed,
    Object? pausedShouldShowInitialPull = freezed,
    Object? pausedRepStartTriggered = freezed,
    Object? pausedAnimationState = freezed,
    Object? lazySessionDeviceId = freezed,
    Object? lazySessionCorrelationId = freezed,
  }) {
    return _then(_$TrainingModeStateImpl(
      isTrainingActive: null == isTrainingActive
          ? _value.isTrainingActive
          : isTrainingActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isConnected: null == isConnected
          ? _value.isConnected
          : isConnected // ignore: cast_nullable_to_non_nullable
              as bool,
      isStarting: null == isStarting
          ? _value.isStarting
          : isStarting // ignore: cast_nullable_to_non_nullable
              as bool,
      isStopping: null == isStopping
          ? _value.isStopping
          : isStopping // ignore: cast_nullable_to_non_nullable
              as bool,
      hasCharacteristics: null == hasCharacteristics
          ? _value.hasCharacteristics
          : hasCharacteristics // ignore: cast_nullable_to_non_nullable
              as bool,
      currentSession: freezed == currentSession
          ? _value.currentSession
          : currentSession // ignore: cast_nullable_to_non_nullable
              as TrainingSessionEntity?,
      unsavedSession: freezed == unsavedSession
          ? _value.unsavedSession
          : unsavedSession // ignore: cast_nullable_to_non_nullable
              as TrainingSessionEntity?,
      recentDataBuffer: null == recentDataBuffer
          ? _value._recentDataBuffer
          : recentDataBuffer // ignore: cast_nullable_to_non_nullable
              as List<double>,
      lastGestureState: null == lastGestureState
          ? _value.lastGestureState
          : lastGestureState // ignore: cast_nullable_to_non_nullable
              as int,
      currentGestureState: null == currentGestureState
          ? _value.currentGestureState
          : currentGestureState // ignore: cast_nullable_to_non_nullable
              as int,
      recentGestureEvents: null == recentGestureEvents
          ? _value._recentGestureEvents
          : recentGestureEvents // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      currentHallSensorState: null == currentHallSensorState
          ? _value.currentHallSensorState
          : currentHallSensorState // ignore: cast_nullable_to_non_nullable
              as int,
      selectedHand: null == selectedHand
          ? _value.selectedHand
          : selectedHand // ignore: cast_nullable_to_non_nullable
              as HandSelection,
      trainingType: null == trainingType
          ? _value.trainingType
          : trainingType // ignore: cast_nullable_to_non_nullable
              as String,
      isAutoSwitchingEnabled: null == isAutoSwitchingEnabled
          ? _value.isAutoSwitchingEnabled
          : isAutoSwitchingEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      currentLeftVoltage: null == currentLeftVoltage
          ? _value.currentLeftVoltage
          : currentLeftVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      currentRightVoltage: null == currentRightVoltage
          ? _value.currentRightVoltage
          : currentRightVoltage // ignore: cast_nullable_to_non_nullable
              as double,
      hallTriggered: null == hallTriggered
          ? _value.hallTriggered
          : hallTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
      enduranceTrainingCompleted: null == enduranceTrainingCompleted
          ? _value.enduranceTrainingCompleted
          : enduranceTrainingCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      isSkipInProgress: null == isSkipInProgress
          ? _value.isSkipInProgress
          : isSkipInProgress // ignore: cast_nullable_to_non_nullable
              as bool,
      skipRepTriggered: null == skipRepTriggered
          ? _value.skipRepTriggered
          : skipRepTriggered // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      lastDataReceived: freezed == lastDataReceived
          ? _value.lastDataReceived
          : lastDataReceived // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      isBackgroundPaused: null == isBackgroundPaused
          ? _value.isBackgroundPaused
          : isBackgroundPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      pausedDataIndex: freezed == pausedDataIndex
          ? _value.pausedDataIndex
          : pausedDataIndex // ignore: cast_nullable_to_non_nullable
              as int?,
      backgroundTime: freezed == backgroundTime
          ? _value.backgroundTime
          : backgroundTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      pausedEndurancePhase: freezed == pausedEndurancePhase
          ? _value.pausedEndurancePhase
          : pausedEndurancePhase // ignore: cast_nullable_to_non_nullable
              as String?,
      pausedRemainingHoldTime: freezed == pausedRemainingHoldTime
          ? _value.pausedRemainingHoldTime
          : pausedRemainingHoldTime // ignore: cast_nullable_to_non_nullable
              as int?,
      pausedRemainingRestTime: freezed == pausedRemainingRestTime
          ? _value.pausedRemainingRestTime
          : pausedRemainingRestTime // ignore: cast_nullable_to_non_nullable
              as int?,
      pausedIsInHoldPhase: freezed == pausedIsInHoldPhase
          ? _value.pausedIsInHoldPhase
          : pausedIsInHoldPhase // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedIsInRestPhase: freezed == pausedIsInRestPhase
          ? _value.pausedIsInRestPhase
          : pausedIsInRestPhase // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedRestType: freezed == pausedRestType
          ? _value.pausedRestType
          : pausedRestType // ignore: cast_nullable_to_non_nullable
              as String?,
      pausedIsShowingDown: freezed == pausedIsShowingDown
          ? _value.pausedIsShowingDown
          : pausedIsShowingDown // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedIsPostRestDown: freezed == pausedIsPostRestDown
          ? _value.pausedIsPostRestDown
          : pausedIsPostRestDown // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedIsFailedDown: freezed == pausedIsFailedDown
          ? _value.pausedIsFailedDown
          : pausedIsFailedDown // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedShouldShowInitialPull: freezed == pausedShouldShowInitialPull
          ? _value.pausedShouldShowInitialPull
          : pausedShouldShowInitialPull // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedRepStartTriggered: freezed == pausedRepStartTriggered
          ? _value.pausedRepStartTriggered
          : pausedRepStartTriggered // ignore: cast_nullable_to_non_nullable
              as bool?,
      pausedAnimationState: freezed == pausedAnimationState
          ? _value._pausedAnimationState
          : pausedAnimationState // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      lazySessionDeviceId: freezed == lazySessionDeviceId
          ? _value.lazySessionDeviceId
          : lazySessionDeviceId // ignore: cast_nullable_to_non_nullable
              as String?,
      lazySessionCorrelationId: freezed == lazySessionCorrelationId
          ? _value.lazySessionCorrelationId
          : lazySessionCorrelationId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$TrainingModeStateImpl implements _TrainingModeState {
  const _$TrainingModeStateImpl(
      {this.isTrainingActive = false,
      this.isConnected = false,
      this.isStarting = false,
      this.isStopping = false,
      this.hasCharacteristics = false,
      this.currentSession,
      this.unsavedSession,
      final List<double> recentDataBuffer = const [],
      this.lastGestureState = 0,
      this.currentGestureState = 0,
      final List<DateTime> recentGestureEvents = const [],
      this.currentHallSensorState = 0x00,
      this.selectedHand = HandSelection.none,
      this.trainingType = '',
      this.isAutoSwitchingEnabled = false,
      this.currentLeftVoltage = 1.5,
      this.currentRightVoltage = 1.5,
      this.hallTriggered = false,
      this.enduranceTrainingCompleted = false,
      this.isSkipInProgress = false,
      this.skipRepTriggered = false,
      this.errorMessage,
      this.lastDataReceived,
      this.isBackgroundPaused = false,
      this.pausedDataIndex,
      this.backgroundTime,
      this.pausedEndurancePhase,
      this.pausedRemainingHoldTime,
      this.pausedRemainingRestTime,
      this.pausedIsInHoldPhase = false,
      this.pausedIsInRestPhase = false,
      this.pausedRestType,
      this.pausedIsShowingDown = false,
      this.pausedIsPostRestDown = false,
      this.pausedIsFailedDown = false,
      this.pausedShouldShowInitialPull = false,
      this.pausedRepStartTriggered = false,
      final Map<String, dynamic>? pausedAnimationState,
      this.lazySessionDeviceId,
      this.lazySessionCorrelationId})
      : _recentDataBuffer = recentDataBuffer,
        _recentGestureEvents = recentGestureEvents,
        _pausedAnimationState = pausedAnimationState;

  @override
  @JsonKey()
  final bool isTrainingActive;
  @override
  @JsonKey()
  final bool isConnected;
  @override
  @JsonKey()
  final bool isStarting;
  @override
  @JsonKey()
  final bool isStopping;
  @override
  @JsonKey()
  final bool hasCharacteristics;
  @override
  final TrainingSessionEntity? currentSession;
  @override
  final TrainingSessionEntity? unsavedSession;
// Completed session awaiting save/discard decision
  final List<double> _recentDataBuffer;
// Completed session awaiting save/discard decision
  @override
  @JsonKey()
  List<double> get recentDataBuffer {
    if (_recentDataBuffer is EqualUnmodifiableListView)
      return _recentDataBuffer;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recentDataBuffer);
  }

  @override
  @JsonKey()
  final int lastGestureState;
  @override
  @JsonKey()
  final int currentGestureState;
  final List<DateTime> _recentGestureEvents;
  @override
  @JsonKey()
  List<DateTime> get recentGestureEvents {
    if (_recentGestureEvents is EqualUnmodifiableListView)
      return _recentGestureEvents;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_recentGestureEvents);
  }

  @override
  @JsonKey()
  final int currentHallSensorState;
  @override
  @JsonKey()
  final HandSelection selectedHand;
  @override
  @JsonKey()
  final String trainingType;
  @override
  @JsonKey()
  final bool isAutoSwitchingEnabled;
  @override
  @JsonKey()
  final double currentLeftVoltage;
  @override
  @JsonKey()
  final double currentRightVoltage;
  @override
  @JsonKey()
  final bool hallTriggered;
  @override
  @JsonKey()
  final bool enduranceTrainingCompleted;
  @override
  @JsonKey()
  final bool isSkipInProgress;
  @override
  @JsonKey()
  final bool skipRepTriggered;
  @override
  final String? errorMessage;
  @override
  final DateTime? lastDataReceived;
// Background pause/resume state for max pull training
  @override
  @JsonKey()
  final bool isBackgroundPaused;
  @override
  final int? pausedDataIndex;
  @override
  final DateTime? backgroundTime;
// Enhanced endurance pause state fields
  @override
  final String? pausedEndurancePhase;
// 'pull', 'down', 'rest'
  @override
  final int? pausedRemainingHoldTime;
// Hold timer remaining seconds
  @override
  final int? pausedRemainingRestTime;
// Rest timer remaining seconds
  @override
  @JsonKey()
  final bool? pausedIsInHoldPhase;
// Hold phase active flag
  @override
  @JsonKey()
  final bool? pausedIsInRestPhase;
// Rest phase active flag
  @override
  final String? pausedRestType;
// 'betweenReps', 'betweenSets', 'none'
  @override
  @JsonKey()
  final bool? pausedIsShowingDown;
// DOWN state flag
  @override
  @JsonKey()
  final bool? pausedIsPostRestDown;
// Post-rest DOWN flag
  @override
  @JsonKey()
  final bool? pausedIsFailedDown;
// Failed DOWN flag
  @override
  @JsonKey()
  final bool? pausedShouldShowInitialPull;
// Initial PULL flag
  @override
  @JsonKey()
  final bool? pausedRepStartTriggered;
// Rep start trigger flag
  final Map<String, dynamic>? _pausedAnimationState;
// Rep start trigger flag
  @override
  Map<String, dynamic>? get pausedAnimationState {
    final value = _pausedAnimationState;
    if (value == null) return null;
    if (_pausedAnimationState is EqualUnmodifiableMapView)
      return _pausedAnimationState;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

// Animation service state
// Lazy session creation fields (for max_pull and playground)
  @override
  final String? lazySessionDeviceId;
// Device ID for lazy session creation
  @override
  final String? lazySessionCorrelationId;

  @override
  String toString() {
    return 'TrainingModeState(isTrainingActive: $isTrainingActive, isConnected: $isConnected, isStarting: $isStarting, isStopping: $isStopping, hasCharacteristics: $hasCharacteristics, currentSession: $currentSession, unsavedSession: $unsavedSession, recentDataBuffer: $recentDataBuffer, lastGestureState: $lastGestureState, currentGestureState: $currentGestureState, recentGestureEvents: $recentGestureEvents, currentHallSensorState: $currentHallSensorState, selectedHand: $selectedHand, trainingType: $trainingType, isAutoSwitchingEnabled: $isAutoSwitchingEnabled, currentLeftVoltage: $currentLeftVoltage, currentRightVoltage: $currentRightVoltage, hallTriggered: $hallTriggered, enduranceTrainingCompleted: $enduranceTrainingCompleted, isSkipInProgress: $isSkipInProgress, skipRepTriggered: $skipRepTriggered, errorMessage: $errorMessage, lastDataReceived: $lastDataReceived, isBackgroundPaused: $isBackgroundPaused, pausedDataIndex: $pausedDataIndex, backgroundTime: $backgroundTime, pausedEndurancePhase: $pausedEndurancePhase, pausedRemainingHoldTime: $pausedRemainingHoldTime, pausedRemainingRestTime: $pausedRemainingRestTime, pausedIsInHoldPhase: $pausedIsInHoldPhase, pausedIsInRestPhase: $pausedIsInRestPhase, pausedRestType: $pausedRestType, pausedIsShowingDown: $pausedIsShowingDown, pausedIsPostRestDown: $pausedIsPostRestDown, pausedIsFailedDown: $pausedIsFailedDown, pausedShouldShowInitialPull: $pausedShouldShowInitialPull, pausedRepStartTriggered: $pausedRepStartTriggered, pausedAnimationState: $pausedAnimationState, lazySessionDeviceId: $lazySessionDeviceId, lazySessionCorrelationId: $lazySessionCorrelationId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingModeStateImpl &&
            (identical(other.isTrainingActive, isTrainingActive) ||
                other.isTrainingActive == isTrainingActive) &&
            (identical(other.isConnected, isConnected) ||
                other.isConnected == isConnected) &&
            (identical(other.isStarting, isStarting) ||
                other.isStarting == isStarting) &&
            (identical(other.isStopping, isStopping) ||
                other.isStopping == isStopping) &&
            (identical(other.hasCharacteristics, hasCharacteristics) ||
                other.hasCharacteristics == hasCharacteristics) &&
            (identical(other.currentSession, currentSession) ||
                other.currentSession == currentSession) &&
            (identical(other.unsavedSession, unsavedSession) ||
                other.unsavedSession == unsavedSession) &&
            const DeepCollectionEquality()
                .equals(other._recentDataBuffer, _recentDataBuffer) &&
            (identical(other.lastGestureState, lastGestureState) ||
                other.lastGestureState == lastGestureState) &&
            (identical(other.currentGestureState, currentGestureState) ||
                other.currentGestureState == currentGestureState) &&
            const DeepCollectionEquality()
                .equals(other._recentGestureEvents, _recentGestureEvents) &&
            (identical(other.currentHallSensorState, currentHallSensorState) ||
                other.currentHallSensorState == currentHallSensorState) &&
            (identical(other.selectedHand, selectedHand) ||
                other.selectedHand == selectedHand) &&
            (identical(other.trainingType, trainingType) ||
                other.trainingType == trainingType) &&
            (identical(other.isAutoSwitchingEnabled, isAutoSwitchingEnabled) ||
                other.isAutoSwitchingEnabled == isAutoSwitchingEnabled) &&
            (identical(other.currentLeftVoltage, currentLeftVoltage) ||
                other.currentLeftVoltage == currentLeftVoltage) &&
            (identical(other.currentRightVoltage, currentRightVoltage) ||
                other.currentRightVoltage == currentRightVoltage) &&
            (identical(other.hallTriggered, hallTriggered) ||
                other.hallTriggered == hallTriggered) &&
            (identical(other.enduranceTrainingCompleted, enduranceTrainingCompleted) ||
                other.enduranceTrainingCompleted ==
                    enduranceTrainingCompleted) &&
            (identical(other.isSkipInProgress, isSkipInProgress) ||
                other.isSkipInProgress == isSkipInProgress) &&
            (identical(other.skipRepTriggered, skipRepTriggered) ||
                other.skipRepTriggered == skipRepTriggered) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.lastDataReceived, lastDataReceived) ||
                other.lastDataReceived == lastDataReceived) &&
            (identical(other.isBackgroundPaused, isBackgroundPaused) ||
                other.isBackgroundPaused == isBackgroundPaused) &&
            (identical(other.pausedDataIndex, pausedDataIndex) ||
                other.pausedDataIndex == pausedDataIndex) &&
            (identical(other.backgroundTime, backgroundTime) ||
                other.backgroundTime == backgroundTime) &&
            (identical(other.pausedEndurancePhase, pausedEndurancePhase) ||
                other.pausedEndurancePhase == pausedEndurancePhase) &&
            (identical(other.pausedRemainingHoldTime, pausedRemainingHoldTime) ||
                other.pausedRemainingHoldTime == pausedRemainingHoldTime) &&
            (identical(other.pausedRemainingRestTime, pausedRemainingRestTime) ||
                other.pausedRemainingRestTime == pausedRemainingRestTime) &&
            (identical(other.pausedIsInHoldPhase, pausedIsInHoldPhase) ||
                other.pausedIsInHoldPhase == pausedIsInHoldPhase) &&
            (identical(other.pausedIsInRestPhase, pausedIsInRestPhase) ||
                other.pausedIsInRestPhase == pausedIsInRestPhase) &&
            (identical(other.pausedRestType, pausedRestType) ||
                other.pausedRestType == pausedRestType) &&
            (identical(other.pausedIsShowingDown, pausedIsShowingDown) ||
                other.pausedIsShowingDown == pausedIsShowingDown) &&
            (identical(other.pausedIsPostRestDown, pausedIsPostRestDown) ||
                other.pausedIsPostRestDown == pausedIsPostRestDown) &&
            (identical(other.pausedIsFailedDown, pausedIsFailedDown) ||
                other.pausedIsFailedDown == pausedIsFailedDown) &&
            (identical(other.pausedShouldShowInitialPull, pausedShouldShowInitialPull) ||
                other.pausedShouldShowInitialPull ==
                    pausedShouldShowInitialPull) &&
            (identical(other.pausedRepStartTriggered, pausedRepStartTriggered) || other.pausedRepStartTriggered == pausedRepStartTriggered) &&
            const DeepCollectionEquality().equals(other._pausedAnimationState, _pausedAnimationState) &&
            (identical(other.lazySessionDeviceId, lazySessionDeviceId) || other.lazySessionDeviceId == lazySessionDeviceId) &&
            (identical(other.lazySessionCorrelationId, lazySessionCorrelationId) || other.lazySessionCorrelationId == lazySessionCorrelationId));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        isTrainingActive,
        isConnected,
        isStarting,
        isStopping,
        hasCharacteristics,
        currentSession,
        unsavedSession,
        const DeepCollectionEquality().hash(_recentDataBuffer),
        lastGestureState,
        currentGestureState,
        const DeepCollectionEquality().hash(_recentGestureEvents),
        currentHallSensorState,
        selectedHand,
        trainingType,
        isAutoSwitchingEnabled,
        currentLeftVoltage,
        currentRightVoltage,
        hallTriggered,
        enduranceTrainingCompleted,
        isSkipInProgress,
        skipRepTriggered,
        errorMessage,
        lastDataReceived,
        isBackgroundPaused,
        pausedDataIndex,
        backgroundTime,
        pausedEndurancePhase,
        pausedRemainingHoldTime,
        pausedRemainingRestTime,
        pausedIsInHoldPhase,
        pausedIsInRestPhase,
        pausedRestType,
        pausedIsShowingDown,
        pausedIsPostRestDown,
        pausedIsFailedDown,
        pausedShouldShowInitialPull,
        pausedRepStartTriggered,
        const DeepCollectionEquality().hash(_pausedAnimationState),
        lazySessionDeviceId,
        lazySessionCorrelationId
      ]);

  /// Create a copy of TrainingModeState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingModeStateImplCopyWith<_$TrainingModeStateImpl> get copyWith =>
      __$$TrainingModeStateImplCopyWithImpl<_$TrainingModeStateImpl>(
          this, _$identity);
}

abstract class _TrainingModeState implements TrainingModeState {
  const factory _TrainingModeState(
      {final bool isTrainingActive,
      final bool isConnected,
      final bool isStarting,
      final bool isStopping,
      final bool hasCharacteristics,
      final TrainingSessionEntity? currentSession,
      final TrainingSessionEntity? unsavedSession,
      final List<double> recentDataBuffer,
      final int lastGestureState,
      final int currentGestureState,
      final List<DateTime> recentGestureEvents,
      final int currentHallSensorState,
      final HandSelection selectedHand,
      final String trainingType,
      final bool isAutoSwitchingEnabled,
      final double currentLeftVoltage,
      final double currentRightVoltage,
      final bool hallTriggered,
      final bool enduranceTrainingCompleted,
      final bool isSkipInProgress,
      final bool skipRepTriggered,
      final String? errorMessage,
      final DateTime? lastDataReceived,
      final bool isBackgroundPaused,
      final int? pausedDataIndex,
      final DateTime? backgroundTime,
      final String? pausedEndurancePhase,
      final int? pausedRemainingHoldTime,
      final int? pausedRemainingRestTime,
      final bool? pausedIsInHoldPhase,
      final bool? pausedIsInRestPhase,
      final String? pausedRestType,
      final bool? pausedIsShowingDown,
      final bool? pausedIsPostRestDown,
      final bool? pausedIsFailedDown,
      final bool? pausedShouldShowInitialPull,
      final bool? pausedRepStartTriggered,
      final Map<String, dynamic>? pausedAnimationState,
      final String? lazySessionDeviceId,
      final String? lazySessionCorrelationId}) = _$TrainingModeStateImpl;

  @override
  bool get isTrainingActive;
  @override
  bool get isConnected;
  @override
  bool get isStarting;
  @override
  bool get isStopping;
  @override
  bool get hasCharacteristics;
  @override
  TrainingSessionEntity? get currentSession;
  @override
  TrainingSessionEntity?
      get unsavedSession; // Completed session awaiting save/discard decision
  @override
  List<double> get recentDataBuffer;
  @override
  int get lastGestureState;
  @override
  int get currentGestureState;
  @override
  List<DateTime> get recentGestureEvents;
  @override
  int get currentHallSensorState;
  @override
  HandSelection get selectedHand;
  @override
  String get trainingType;
  @override
  bool get isAutoSwitchingEnabled;
  @override
  double get currentLeftVoltage;
  @override
  double get currentRightVoltage;
  @override
  bool get hallTriggered;
  @override
  bool get enduranceTrainingCompleted;
  @override
  bool get isSkipInProgress;
  @override
  bool get skipRepTriggered;
  @override
  String? get errorMessage;
  @override
  DateTime?
      get lastDataReceived; // Background pause/resume state for max pull training
  @override
  bool get isBackgroundPaused;
  @override
  int? get pausedDataIndex;
  @override
  DateTime? get backgroundTime; // Enhanced endurance pause state fields
  @override
  String? get pausedEndurancePhase; // 'pull', 'down', 'rest'
  @override
  int? get pausedRemainingHoldTime; // Hold timer remaining seconds
  @override
  int? get pausedRemainingRestTime; // Rest timer remaining seconds
  @override
  bool? get pausedIsInHoldPhase; // Hold phase active flag
  @override
  bool? get pausedIsInRestPhase; // Rest phase active flag
  @override
  String? get pausedRestType; // 'betweenReps', 'betweenSets', 'none'
  @override
  bool? get pausedIsShowingDown; // DOWN state flag
  @override
  bool? get pausedIsPostRestDown; // Post-rest DOWN flag
  @override
  bool? get pausedIsFailedDown; // Failed DOWN flag
  @override
  bool? get pausedShouldShowInitialPull; // Initial PULL flag
  @override
  bool? get pausedRepStartTriggered; // Rep start trigger flag
  @override
  Map<String, dynamic>? get pausedAnimationState; // Animation service state
// Lazy session creation fields (for max_pull and playground)
  @override
  String? get lazySessionDeviceId; // Device ID for lazy session creation
  @override
  String? get lazySessionCorrelationId;

  /// Create a copy of TrainingModeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingModeStateImplCopyWith<_$TrainingModeStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TrainingSessionStats {
  double get min => throw _privateConstructorUsedError;
  double get max => throw _privateConstructorUsedError;
  double get average => throw _privateConstructorUsedError;
  double get standardDeviation => throw _privateConstructorUsedError;
  int get sampleCount => throw _privateConstructorUsedError;
  double get dataRate => throw _privateConstructorUsedError;
  int get gestureEventCount => throw _privateConstructorUsedError;
  double get gestureRate => throw _privateConstructorUsedError;
  DateTime? get lastGestureTime => throw _privateConstructorUsedError;

  /// Create a copy of TrainingSessionStats
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrainingSessionStatsCopyWith<TrainingSessionStats> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrainingSessionStatsCopyWith<$Res> {
  factory $TrainingSessionStatsCopyWith(TrainingSessionStats value,
          $Res Function(TrainingSessionStats) then) =
      _$TrainingSessionStatsCopyWithImpl<$Res, TrainingSessionStats>;
  @useResult
  $Res call(
      {double min,
      double max,
      double average,
      double standardDeviation,
      int sampleCount,
      double dataRate,
      int gestureEventCount,
      double gestureRate,
      DateTime? lastGestureTime});
}

/// @nodoc
class _$TrainingSessionStatsCopyWithImpl<$Res,
        $Val extends TrainingSessionStats>
    implements $TrainingSessionStatsCopyWith<$Res> {
  _$TrainingSessionStatsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrainingSessionStats
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? min = null,
    Object? max = null,
    Object? average = null,
    Object? standardDeviation = null,
    Object? sampleCount = null,
    Object? dataRate = null,
    Object? gestureEventCount = null,
    Object? gestureRate = null,
    Object? lastGestureTime = freezed,
  }) {
    return _then(_value.copyWith(
      min: null == min
          ? _value.min
          : min // ignore: cast_nullable_to_non_nullable
              as double,
      max: null == max
          ? _value.max
          : max // ignore: cast_nullable_to_non_nullable
              as double,
      average: null == average
          ? _value.average
          : average // ignore: cast_nullable_to_non_nullable
              as double,
      standardDeviation: null == standardDeviation
          ? _value.standardDeviation
          : standardDeviation // ignore: cast_nullable_to_non_nullable
              as double,
      sampleCount: null == sampleCount
          ? _value.sampleCount
          : sampleCount // ignore: cast_nullable_to_non_nullable
              as int,
      dataRate: null == dataRate
          ? _value.dataRate
          : dataRate // ignore: cast_nullable_to_non_nullable
              as double,
      gestureEventCount: null == gestureEventCount
          ? _value.gestureEventCount
          : gestureEventCount // ignore: cast_nullable_to_non_nullable
              as int,
      gestureRate: null == gestureRate
          ? _value.gestureRate
          : gestureRate // ignore: cast_nullable_to_non_nullable
              as double,
      lastGestureTime: freezed == lastGestureTime
          ? _value.lastGestureTime
          : lastGestureTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrainingSessionStatsImplCopyWith<$Res>
    implements $TrainingSessionStatsCopyWith<$Res> {
  factory _$$TrainingSessionStatsImplCopyWith(_$TrainingSessionStatsImpl value,
          $Res Function(_$TrainingSessionStatsImpl) then) =
      __$$TrainingSessionStatsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {double min,
      double max,
      double average,
      double standardDeviation,
      int sampleCount,
      double dataRate,
      int gestureEventCount,
      double gestureRate,
      DateTime? lastGestureTime});
}

/// @nodoc
class __$$TrainingSessionStatsImplCopyWithImpl<$Res>
    extends _$TrainingSessionStatsCopyWithImpl<$Res, _$TrainingSessionStatsImpl>
    implements _$$TrainingSessionStatsImplCopyWith<$Res> {
  __$$TrainingSessionStatsImplCopyWithImpl(_$TrainingSessionStatsImpl _value,
      $Res Function(_$TrainingSessionStatsImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrainingSessionStats
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? min = null,
    Object? max = null,
    Object? average = null,
    Object? standardDeviation = null,
    Object? sampleCount = null,
    Object? dataRate = null,
    Object? gestureEventCount = null,
    Object? gestureRate = null,
    Object? lastGestureTime = freezed,
  }) {
    return _then(_$TrainingSessionStatsImpl(
      min: null == min
          ? _value.min
          : min // ignore: cast_nullable_to_non_nullable
              as double,
      max: null == max
          ? _value.max
          : max // ignore: cast_nullable_to_non_nullable
              as double,
      average: null == average
          ? _value.average
          : average // ignore: cast_nullable_to_non_nullable
              as double,
      standardDeviation: null == standardDeviation
          ? _value.standardDeviation
          : standardDeviation // ignore: cast_nullable_to_non_nullable
              as double,
      sampleCount: null == sampleCount
          ? _value.sampleCount
          : sampleCount // ignore: cast_nullable_to_non_nullable
              as int,
      dataRate: null == dataRate
          ? _value.dataRate
          : dataRate // ignore: cast_nullable_to_non_nullable
              as double,
      gestureEventCount: null == gestureEventCount
          ? _value.gestureEventCount
          : gestureEventCount // ignore: cast_nullable_to_non_nullable
              as int,
      gestureRate: null == gestureRate
          ? _value.gestureRate
          : gestureRate // ignore: cast_nullable_to_non_nullable
              as double,
      lastGestureTime: freezed == lastGestureTime
          ? _value.lastGestureTime
          : lastGestureTime // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$TrainingSessionStatsImpl implements _TrainingSessionStats {
  const _$TrainingSessionStatsImpl(
      {required this.min,
      required this.max,
      required this.average,
      required this.standardDeviation,
      required this.sampleCount,
      required this.dataRate,
      this.gestureEventCount = 0,
      this.gestureRate = 0.0,
      this.lastGestureTime});

  @override
  final double min;
  @override
  final double max;
  @override
  final double average;
  @override
  final double standardDeviation;
  @override
  final int sampleCount;
  @override
  final double dataRate;
  @override
  @JsonKey()
  final int gestureEventCount;
  @override
  @JsonKey()
  final double gestureRate;
  @override
  final DateTime? lastGestureTime;

  @override
  String toString() {
    return 'TrainingSessionStats(min: $min, max: $max, average: $average, standardDeviation: $standardDeviation, sampleCount: $sampleCount, dataRate: $dataRate, gestureEventCount: $gestureEventCount, gestureRate: $gestureRate, lastGestureTime: $lastGestureTime)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrainingSessionStatsImpl &&
            (identical(other.min, min) || other.min == min) &&
            (identical(other.max, max) || other.max == max) &&
            (identical(other.average, average) || other.average == average) &&
            (identical(other.standardDeviation, standardDeviation) ||
                other.standardDeviation == standardDeviation) &&
            (identical(other.sampleCount, sampleCount) ||
                other.sampleCount == sampleCount) &&
            (identical(other.dataRate, dataRate) ||
                other.dataRate == dataRate) &&
            (identical(other.gestureEventCount, gestureEventCount) ||
                other.gestureEventCount == gestureEventCount) &&
            (identical(other.gestureRate, gestureRate) ||
                other.gestureRate == gestureRate) &&
            (identical(other.lastGestureTime, lastGestureTime) ||
                other.lastGestureTime == lastGestureTime));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      min,
      max,
      average,
      standardDeviation,
      sampleCount,
      dataRate,
      gestureEventCount,
      gestureRate,
      lastGestureTime);

  /// Create a copy of TrainingSessionStats
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrainingSessionStatsImplCopyWith<_$TrainingSessionStatsImpl>
      get copyWith =>
          __$$TrainingSessionStatsImplCopyWithImpl<_$TrainingSessionStatsImpl>(
              this, _$identity);
}

abstract class _TrainingSessionStats implements TrainingSessionStats {
  const factory _TrainingSessionStats(
      {required final double min,
      required final double max,
      required final double average,
      required final double standardDeviation,
      required final int sampleCount,
      required final double dataRate,
      final int gestureEventCount,
      final double gestureRate,
      final DateTime? lastGestureTime}) = _$TrainingSessionStatsImpl;

  @override
  double get min;
  @override
  double get max;
  @override
  double get average;
  @override
  double get standardDeviation;
  @override
  int get sampleCount;
  @override
  double get dataRate;
  @override
  int get gestureEventCount;
  @override
  double get gestureRate;
  @override
  DateTime? get lastGestureTime;

  /// Create a copy of TrainingSessionStats
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrainingSessionStatsImplCopyWith<_$TrainingSessionStatsImpl>
      get copyWith => throw _privateConstructorUsedError;
}
