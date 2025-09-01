import 'package:freezed_annotation/freezed_annotation.dart';

part 'session_filter_entity.freezed.dart';

@freezed
class SessionFilterEntity with _$SessionFilterEntity {
  const factory SessionFilterEntity({
    DateTime? startDate,
    DateTime? endDate,
    String? sessionRating,
    String? deviceId,
    String? deviceName,
  }) = _SessionFilterEntity;

  const SessionFilterEntity._();

  bool get hasActiveFilters => 
      startDate != null || 
      endDate != null || 
      sessionRating != null || 
      deviceId != null;

  int get activeFilterCount {
    int count = 0;
    if (startDate != null || endDate != null) count++;
    if (sessionRating != null) count++;
    if (deviceId != null) count++;
    return count;
  }
}