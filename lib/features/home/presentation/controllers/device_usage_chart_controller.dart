import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../states/device_usage_chart_state.dart';
import '../../domain/entities/device_usage_chart_data_entity.dart';
import '../../domain/usecases/get_device_usage_distribution_usecase.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/device_usage_chart_providers.dart';
import '../../../../core/providers/first_sync_provider.dart';
import '../../../../core/errors/failures.dart';

part 'device_usage_chart_controller.g.dart';

@riverpod
class DeviceUsageChartController extends _$DeviceUsageChartController {
  static const String _dateRangeKey = 'device_usage_chart_date_range';

  // Read when used: build() runs again on the same instance after the first
  // sync, so nothing here may be assigned once in build().
  GetDeviceUsageDistributionUseCase get _getDistributionUseCase =>
      ref.read(getDeviceUsageDistributionUseCaseProvider);

  @override
  DeviceUsageChartState build() {
    // Built (and loaded) again once the first sync has brought the data
    ref.watch(firstSyncProvider);

    // Load initial data when controller is built
    Future.microtask(() => _initialize());

    return const DeviceUsageChartState();
  }

  Future<void> _initialize() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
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
          savedRangeIndex < DeviceUsageDateRange.values.length) {
        final savedRange = DeviceUsageDateRange.values[savedRangeIndex];
        state = state.copyWith(selectedDateRange: savedRange);
      }
    } catch (e) {
      // Silently fail if settings cannot be loaded
    }
  }

  Future<void> _saveDateRange(DeviceUsageDateRange dateRange) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_dateRangeKey, dateRange.index);
    } catch (e) {
      // Silently fail if settings cannot be saved
    }
  }

  /// Counts loads; only the latest one may set the state, so a slow answer
  /// for an earlier date range can't replace the one now shown.
  int _loadToken = 0;

  Future<void> loadChartData() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      return;
    }
    final token = ++_loadToken;

    state = state.copyWith(isLoading: true, error: null, hasError: false);

    try {
      final chartData = await _getDistributionUseCase.call(
        userId: currentUser.id,
        dateRange: state.selectedDateRange,
      );

      if (token != _loadToken) return;
      state = state.copyWith(
        isLoading: false,
        hasError: false,
        error: null,
        chartData: chartData,
      );
    } catch (e) {
      if (token != _loadToken) return;
      state = state.copyWith(
        isLoading: false,
        hasError: true,
        error: e is Failure ? e.message : 'Failed to load chart data: $e',
        chartData: null,
      );
    }
  }

  Future<void> applySettingsAndReload(DeviceUsageDateRange dateRange) async {
    state = state.copyWith(selectedDateRange: dateRange);
    await _saveDateRange(dateRange);
    await loadChartData();
  }

  Future<void> refresh() async {
    await loadChartData();
  }
}
