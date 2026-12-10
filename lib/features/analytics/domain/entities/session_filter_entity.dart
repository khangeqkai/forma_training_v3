import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_filter_entity.freezed.dart';

enum SessionType {
  all,
  maxPull,
  training;

  String get displayName {
    switch (this) {
      case SessionType.all:
        return 'All Sessions';
      case SessionType.maxPull:
        return 'Max Pull';
      case SessionType.training:
        return 'Training';
    }
  }
}

@freezed
class SessionFilterEntity with _$SessionFilterEntity {
  const factory SessionFilterEntity({
    DateTime? startDate,
    DateTime? endDate,
    String? sessionRating,
    String? deviceId,
    String? deviceName,
    @Default(SessionType.all) SessionType sessionType,
  }) = _SessionFilterEntity;

  const SessionFilterEntity._();

  /// Whether a session with these values passes the rating, device and
  /// date filters. For sessions filtered in memory (training sessions);
  /// max pull sessions are filtered by their query.
  bool matches({
    required String sessionRating,
    required String? deviceId,
    required DateTime time,
  }) {
    if (this.sessionRating != null && sessionRating != this.sessionRating) {
      return false;
    }
    if (this.deviceId != null && deviceId != this.deviceId) return false;
    final start = rangeStart;
    if (start != null && time.isBefore(start)) return false;
    final end = rangeEndExclusive;
    if (end != null && !time.isBefore(end)) return false;
    return true;
  }

  /// Start of the first chosen day (local midnight).
  DateTime? get rangeStart => startDate == null
      ? null
      : DateTime(startDate!.year, startDate!.month, startDate!.day);

  /// Start of the day after the last chosen day: the range ends before it,
  /// so the whole end day is included.
  DateTime? get rangeEndExclusive => endDate == null
      ? null
      : DateTime(endDate!.year, endDate!.month, endDate!.day + 1);

  bool get hasActiveFilters =>
      startDate != null ||
      endDate != null ||
      sessionRating != null ||
      deviceId != null ||
      sessionType != SessionType.all;

  int get activeFilterCount {
    int count = 0;
    if (startDate != null || endDate != null) count++;
    if (sessionRating != null) count++;
    if (deviceId != null) count++;
    if (sessionType != SessionType.all) count++;
    return count;
  }
}