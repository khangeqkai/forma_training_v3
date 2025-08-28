// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'firmware_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

FirmwareModel _$FirmwareModelFromJson(Map<String, dynamic> json) {
  return _FirmwareModel.fromJson(json);
}

/// @nodoc
mixin _$FirmwareModel {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'file_name')
  String get fileName => throw _privateConstructorUsedError;
  String get version => throw _privateConstructorUsedError;
  @JsonKey(name: 'file_size')
  int get fileSize => throw _privateConstructorUsedError;
  @JsonKey(name: 'download_url')
  String get downloadUrl => throw _privateConstructorUsedError;
  @JsonKey(name: 'hardware_version')
  String get hardwareVersion => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'release_date')
  DateTime get releaseDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_stable')
  bool get isStable => throw _privateConstructorUsedError;
  @JsonKey(name: 'crc32_checksum')
  String? get crc32Checksum => throw _privateConstructorUsedError;
  @JsonKey(name: 'release_notes')
  String? get releaseNotes => throw _privateConstructorUsedError;
  @JsonKey(name: 'compatible_devices')
  List<String>? get compatibleDevices => throw _privateConstructorUsedError;

  /// Serializes this FirmwareModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FirmwareModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FirmwareModelCopyWith<FirmwareModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FirmwareModelCopyWith<$Res> {
  factory $FirmwareModelCopyWith(
          FirmwareModel value, $Res Function(FirmwareModel) then) =
      _$FirmwareModelCopyWithImpl<$Res, FirmwareModel>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'file_name') String fileName,
      String version,
      @JsonKey(name: 'file_size') int fileSize,
      @JsonKey(name: 'download_url') String downloadUrl,
      @JsonKey(name: 'hardware_version') String hardwareVersion,
      String description,
      @JsonKey(name: 'release_date') DateTime releaseDate,
      @JsonKey(name: 'is_stable') bool isStable,
      @JsonKey(name: 'crc32_checksum') String? crc32Checksum,
      @JsonKey(name: 'release_notes') String? releaseNotes,
      @JsonKey(name: 'compatible_devices') List<String>? compatibleDevices});
}

/// @nodoc
class _$FirmwareModelCopyWithImpl<$Res, $Val extends FirmwareModel>
    implements $FirmwareModelCopyWith<$Res> {
  _$FirmwareModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FirmwareModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fileName = null,
    Object? version = null,
    Object? fileSize = null,
    Object? downloadUrl = null,
    Object? hardwareVersion = null,
    Object? description = null,
    Object? releaseDate = null,
    Object? isStable = null,
    Object? crc32Checksum = freezed,
    Object? releaseNotes = freezed,
    Object? compatibleDevices = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      fileName: null == fileName
          ? _value.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as String,
      fileSize: null == fileSize
          ? _value.fileSize
          : fileSize // ignore: cast_nullable_to_non_nullable
              as int,
      downloadUrl: null == downloadUrl
          ? _value.downloadUrl
          : downloadUrl // ignore: cast_nullable_to_non_nullable
              as String,
      hardwareVersion: null == hardwareVersion
          ? _value.hardwareVersion
          : hardwareVersion // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      releaseDate: null == releaseDate
          ? _value.releaseDate
          : releaseDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isStable: null == isStable
          ? _value.isStable
          : isStable // ignore: cast_nullable_to_non_nullable
              as bool,
      crc32Checksum: freezed == crc32Checksum
          ? _value.crc32Checksum
          : crc32Checksum // ignore: cast_nullable_to_non_nullable
              as String?,
      releaseNotes: freezed == releaseNotes
          ? _value.releaseNotes
          : releaseNotes // ignore: cast_nullable_to_non_nullable
              as String?,
      compatibleDevices: freezed == compatibleDevices
          ? _value.compatibleDevices
          : compatibleDevices // ignore: cast_nullable_to_non_nullable
              as List<String>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$FirmwareModelImplCopyWith<$Res>
    implements $FirmwareModelCopyWith<$Res> {
  factory _$$FirmwareModelImplCopyWith(
          _$FirmwareModelImpl value, $Res Function(_$FirmwareModelImpl) then) =
      __$$FirmwareModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'file_name') String fileName,
      String version,
      @JsonKey(name: 'file_size') int fileSize,
      @JsonKey(name: 'download_url') String downloadUrl,
      @JsonKey(name: 'hardware_version') String hardwareVersion,
      String description,
      @JsonKey(name: 'release_date') DateTime releaseDate,
      @JsonKey(name: 'is_stable') bool isStable,
      @JsonKey(name: 'crc32_checksum') String? crc32Checksum,
      @JsonKey(name: 'release_notes') String? releaseNotes,
      @JsonKey(name: 'compatible_devices') List<String>? compatibleDevices});
}

/// @nodoc
class __$$FirmwareModelImplCopyWithImpl<$Res>
    extends _$FirmwareModelCopyWithImpl<$Res, _$FirmwareModelImpl>
    implements _$$FirmwareModelImplCopyWith<$Res> {
  __$$FirmwareModelImplCopyWithImpl(
      _$FirmwareModelImpl _value, $Res Function(_$FirmwareModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of FirmwareModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? fileName = null,
    Object? version = null,
    Object? fileSize = null,
    Object? downloadUrl = null,
    Object? hardwareVersion = null,
    Object? description = null,
    Object? releaseDate = null,
    Object? isStable = null,
    Object? crc32Checksum = freezed,
    Object? releaseNotes = freezed,
    Object? compatibleDevices = freezed,
  }) {
    return _then(_$FirmwareModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      fileName: null == fileName
          ? _value.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      version: null == version
          ? _value.version
          : version // ignore: cast_nullable_to_non_nullable
              as String,
      fileSize: null == fileSize
          ? _value.fileSize
          : fileSize // ignore: cast_nullable_to_non_nullable
              as int,
      downloadUrl: null == downloadUrl
          ? _value.downloadUrl
          : downloadUrl // ignore: cast_nullable_to_non_nullable
              as String,
      hardwareVersion: null == hardwareVersion
          ? _value.hardwareVersion
          : hardwareVersion // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      releaseDate: null == releaseDate
          ? _value.releaseDate
          : releaseDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isStable: null == isStable
          ? _value.isStable
          : isStable // ignore: cast_nullable_to_non_nullable
              as bool,
      crc32Checksum: freezed == crc32Checksum
          ? _value.crc32Checksum
          : crc32Checksum // ignore: cast_nullable_to_non_nullable
              as String?,
      releaseNotes: freezed == releaseNotes
          ? _value.releaseNotes
          : releaseNotes // ignore: cast_nullable_to_non_nullable
              as String?,
      compatibleDevices: freezed == compatibleDevices
          ? _value._compatibleDevices
          : compatibleDevices // ignore: cast_nullable_to_non_nullable
              as List<String>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$FirmwareModelImpl implements _FirmwareModel {
  const _$FirmwareModelImpl(
      {required this.id,
      @JsonKey(name: 'file_name') required this.fileName,
      required this.version,
      @JsonKey(name: 'file_size') required this.fileSize,
      @JsonKey(name: 'download_url') required this.downloadUrl,
      @JsonKey(name: 'hardware_version') required this.hardwareVersion,
      required this.description,
      @JsonKey(name: 'release_date') required this.releaseDate,
      @JsonKey(name: 'is_stable') required this.isStable,
      @JsonKey(name: 'crc32_checksum') this.crc32Checksum,
      @JsonKey(name: 'release_notes') this.releaseNotes,
      @JsonKey(name: 'compatible_devices')
      final List<String>? compatibleDevices})
      : _compatibleDevices = compatibleDevices;

  factory _$FirmwareModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$FirmwareModelImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'file_name')
  final String fileName;
  @override
  final String version;
  @override
  @JsonKey(name: 'file_size')
  final int fileSize;
  @override
  @JsonKey(name: 'download_url')
  final String downloadUrl;
  @override
  @JsonKey(name: 'hardware_version')
  final String hardwareVersion;
  @override
  final String description;
  @override
  @JsonKey(name: 'release_date')
  final DateTime releaseDate;
  @override
  @JsonKey(name: 'is_stable')
  final bool isStable;
  @override
  @JsonKey(name: 'crc32_checksum')
  final String? crc32Checksum;
  @override
  @JsonKey(name: 'release_notes')
  final String? releaseNotes;
  final List<String>? _compatibleDevices;
  @override
  @JsonKey(name: 'compatible_devices')
  List<String>? get compatibleDevices {
    final value = _compatibleDevices;
    if (value == null) return null;
    if (_compatibleDevices is EqualUnmodifiableListView)
      return _compatibleDevices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'FirmwareModel(id: $id, fileName: $fileName, version: $version, fileSize: $fileSize, downloadUrl: $downloadUrl, hardwareVersion: $hardwareVersion, description: $description, releaseDate: $releaseDate, isStable: $isStable, crc32Checksum: $crc32Checksum, releaseNotes: $releaseNotes, compatibleDevices: $compatibleDevices)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FirmwareModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.version, version) || other.version == version) &&
            (identical(other.fileSize, fileSize) ||
                other.fileSize == fileSize) &&
            (identical(other.downloadUrl, downloadUrl) ||
                other.downloadUrl == downloadUrl) &&
            (identical(other.hardwareVersion, hardwareVersion) ||
                other.hardwareVersion == hardwareVersion) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.releaseDate, releaseDate) ||
                other.releaseDate == releaseDate) &&
            (identical(other.isStable, isStable) ||
                other.isStable == isStable) &&
            (identical(other.crc32Checksum, crc32Checksum) ||
                other.crc32Checksum == crc32Checksum) &&
            (identical(other.releaseNotes, releaseNotes) ||
                other.releaseNotes == releaseNotes) &&
            const DeepCollectionEquality()
                .equals(other._compatibleDevices, _compatibleDevices));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      fileName,
      version,
      fileSize,
      downloadUrl,
      hardwareVersion,
      description,
      releaseDate,
      isStable,
      crc32Checksum,
      releaseNotes,
      const DeepCollectionEquality().hash(_compatibleDevices));

  /// Create a copy of FirmwareModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FirmwareModelImplCopyWith<_$FirmwareModelImpl> get copyWith =>
      __$$FirmwareModelImplCopyWithImpl<_$FirmwareModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FirmwareModelImplToJson(
      this,
    );
  }
}

abstract class _FirmwareModel implements FirmwareModel {
  const factory _FirmwareModel(
      {required final String id,
      @JsonKey(name: 'file_name') required final String fileName,
      required final String version,
      @JsonKey(name: 'file_size') required final int fileSize,
      @JsonKey(name: 'download_url') required final String downloadUrl,
      @JsonKey(name: 'hardware_version') required final String hardwareVersion,
      required final String description,
      @JsonKey(name: 'release_date') required final DateTime releaseDate,
      @JsonKey(name: 'is_stable') required final bool isStable,
      @JsonKey(name: 'crc32_checksum') final String? crc32Checksum,
      @JsonKey(name: 'release_notes') final String? releaseNotes,
      @JsonKey(name: 'compatible_devices')
      final List<String>? compatibleDevices}) = _$FirmwareModelImpl;

  factory _FirmwareModel.fromJson(Map<String, dynamic> json) =
      _$FirmwareModelImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'file_name')
  String get fileName;
  @override
  String get version;
  @override
  @JsonKey(name: 'file_size')
  int get fileSize;
  @override
  @JsonKey(name: 'download_url')
  String get downloadUrl;
  @override
  @JsonKey(name: 'hardware_version')
  String get hardwareVersion;
  @override
  String get description;
  @override
  @JsonKey(name: 'release_date')
  DateTime get releaseDate;
  @override
  @JsonKey(name: 'is_stable')
  bool get isStable;
  @override
  @JsonKey(name: 'crc32_checksum')
  String? get crc32Checksum;
  @override
  @JsonKey(name: 'release_notes')
  String? get releaseNotes;
  @override
  @JsonKey(name: 'compatible_devices')
  List<String>? get compatibleDevices;

  /// Create a copy of FirmwareModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FirmwareModelImplCopyWith<_$FirmwareModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
