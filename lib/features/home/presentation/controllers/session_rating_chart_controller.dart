import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../states/session_rating_chart_state.dart';
import '../../domain/entities/session_rating_chart_data_entity.dart';
import '../../domain/usecases/get_session_rating_distribution_usecase.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/session_rating_chart_providers.dart';

part 'session_rating_chart_controller.g.dart';

@riverpod
class SessionRatingChartController extends _$SessionRatingChartController {
  static const String _dateRangeKey = 'session_rating_chart_date_range';

  late final GetSessionRatingDistributionUseCase _getDistributionUseCase;

  @override
  SessionRatingChartState build() {
    _getDistributionUseCase =
        ref.watch(getSessionRatingDistributionUseCaseProvider);

    // Load initial data when controller is built
    Future.microtask(() => _initialize());

    return const SessionRatingChartState();
  }

  Future<void> _initialize() async {
    print('[SessionRatingChart] Starting initialization');
    final currentUser = ref.read(currentUserProvider);
    print('[SessionRatingChart] Current user: ${currentUser?.id}');

    if (currentUser == null) {
      print('[SessionRatingChart] No user authenticated, skipping load');
      return;
    }

    await _loadSavedSettings();
    await loadChartData();
  }

  Future<void> _loadSavedSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedRangeIndex = prefs.getInt(_dateRangeKey);

      if (savedRangeIndex != null &&
          savedRangeIndex >= 0 &&
          savedRangeIndex < SessionRatingDateRange.values.length) {
        final savedRange = SessionRatingDateRange.values[savedRangeIndex];
        state = state.copyWith(selectedDateRange: savedRange);
      }
    } catch (e) {
      // Silently fail if settings cannot be loaded
    }
  }

  Future<void> _saveDateRange(SessionRatingDateRange dateRange) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_dateRangeKey, dateRange.index);
    } catch (e) {
      // Silently fail if settings cannot be saved
    }
  }

  Future<void> loadChartData() async {
    print('[SessionRatingChart] loadChartData called');
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      print('[SessionRatingChart] No user in loadChartData, returning');
      return;
    }

    print('[SessionRatingChart] Setting loading state');
    state = state.copyWith(isLoading: true, error: null, hasError: false);

    try {
      print('[SessionRatingChart] Calling use case for user: ${currentUser.id}, range: ${state.selectedDateRange}');
      final chartData = await _getDistributionUseCase.call(
        userId: currentUser.id,
        dateRange: state.selectedDateRange,
      );

      print('[SessionRatingChart] Got chart data: ${chartData.totalSessions} sessions');
      state = state.copyWith(
        isLoading: false,
        hasError: false,
        error: null,
        chartData: chartData,
      );
    } catch (e, stackTrace) {
      print('[SessionRatingChart] ERROR: $e');
      print('[SessionRatingChart] Stack trace: $stackTrace');
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        error: 'Failed to load chart data: $e',
        chartData: null,
      );
    }
  }

  Future<void> applySettingsAndReload(SessionRatingDateRange dateRange) async {
    state = state.copyWith(selectedDateRange: dateRange);
    await _saveDateRange(dateRange);
    await loadChartData();
  }

  Future<void> refresh() async {
    await loadChartData();
  }
}
