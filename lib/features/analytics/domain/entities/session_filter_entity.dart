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