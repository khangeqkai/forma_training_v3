import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/session_filter_entity.dart';

part 'session_filter_controller.g.dart';

@riverpod
class SessionFilterController extends _$SessionFilterController {
  @override
  SessionFilterEntity build() {
    return const SessionFilterEntity();
  }

  void updateDateRange({DateTime? startDate, DateTime? endDate}) {
    state = state.copyWith(
      startDate: startDate,
      endDate: endDate,
    );
  }

  void updateSessionRating(String? rating) {
    state = state.copyWith(sessionRating: rating);
  }

  void updateDevice({String? deviceId, String? deviceName}) {
    state = state.copyWith(
      deviceId: deviceId,
      deviceName: deviceName,
    );
  }

  void updateSessionType(SessionType sessionType) {
    state = state.copyWith(sessionType: sessionType);
  }

  void clearAllFilters() {
    state = const SessionFilterEntity();
  }

  void clearDateFilter() {
    state = state.copyWith(
      startDate: null,
      endDate: null,
    );
  }

  void clearRatingFilter() {
    state = state.copyWith(sessionRating: null);
  }

  void clearDeviceFilter() {
    state = state.copyWith(
      deviceId: null,
      deviceName: null,
    );
  }
}