import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../states/max_pull_chart_state.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../../domain/usecases/get_max_pull_chart_data_usecase.dart';
import '../../domain/usecases/get_user_training_devices_usecase.dart';
import '../../data/datasources/max_pull_chart_settings_datasource.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/max_pull_chart_providers.dart';

part 'max_pull_chart_controller.g.dart';

@riverpod
class MaxPullChartController extends _$MaxPullChartController {
  late final GetMaxPullChartDataUseCase _getChartDataUseCase;
  late final GetUserTrainingDevicesUseCase _getDevicesUseCase;
  MaxPullChartSettingsDataSource? _settingsDataSource;

  @override
  MaxPullChartState build() {
    _getChartDataUseCase = ref.watch(getMaxPullChartDataUseCaseProvider);
    _getDevicesUseCase = ref.watch(getUserTrainingDevicesUseCaseProvider);

    // Load initial data when controller is built
    Future.microtask(() => _initialize());

    return const MaxPullChartState();
  }

  Future<void> _initialize() async {
    // Initialize settings datasource
    try {
      _settingsDataSource =
          await ref.read(maxPullChartSettingsDataSourceProvider.future);
    } catch (e) {
      // If settings fail to load, continue without them
    }

    await loadAvailableDevices();
    await _loadSavedSettings();
  }

  Future<void> _loadSavedSettings() async {
    if (_settingsDataSource == null) return;

    try {
      // Load saved date range
      final savedDateRange = _settingsDataSource!.loadDateRange();
      if (savedDateRange != null) {
        state = state.copyWith(selectedDateRange: savedDateRange);
      }

      final savedValueMode = _settingsDataSource!.loadValueMode();
      if (savedValueMode != null) {
        state = state.copyWith(valueMode: savedValueMode);
      }

      // Load saved device ID
      final savedDeviceId = _settingsDataSource!.loadSelectedDevice();
      String? deviceToSelect;

      if (savedDeviceId != null &&
          state.availableDevices.any((device) => device.id == savedDeviceId)) {
        // Use saved device if it still exists
        deviceToSelect = savedDeviceId;
      } else {
        // Try to find "Due True Edge" as default
        final dueDevice = state.availableDevices.firstWhere(
          (device) =>
              device.nickname.toLowerCase().contains('due') &&
              device.nickname.toLowerCase().contains('true') &&
              device.nickname.toLowerCase().contains('edge'),
          orElse: () => state.availableDevices.isNotEmpty
              ? state.availableDevices.first
              : throw Exception('No devices'),
        );
        deviceToSelect = dueDevice.id;
      }

      state = state.copyWith(selectedDeviceId: deviceToSelect);
      // Auto-load chart data
      await loadChartData();
    } catch (e) {
      // Silently fail if settings cannot be loaded
    }
  }

  Future<void> loadAvailableDevices() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    state = state.copyWith(isLoadingDevices: true, error: null);

    try {
      final devices = await _getDevicesUseCase.execute(currentUser.id);
      state = state.copyWith(
        availableDevices: devices,
        isLoadingDevices: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingDevices: false,
        error: 'Failed to load devices: $e',
      );
    }
  }

  Future<void> loadChartData() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    if (state.selectedDeviceId == null) {
      // Clear chart if no device selected
      state = state.copyWith(chartData: null);
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final chartData = await _getChartDataUseCase.execute(
        userId: currentUser.id,
        dateRange: state.selectedDateRange,
        deviceIds: [state.selectedDeviceId!], // Single device as list
      );

      state = state.copyWith(
        chartData: chartData,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load chart data: $e',
      );
    }
  }

  void setDateRange(MaxPullDateRange dateRange) {
    if (state.selectedDateRange != dateRange) {
      state = state.copyWith(selectedDateRange: dateRange);
      // Reload chart data with new date range
      loadChartData();
    }
  }

  Future<void> setSelectedDevice(String? deviceId) async {
    if (state.selectedDeviceId != deviceId) {
      state = state.copyWith(selectedDeviceId: deviceId);
      // Save device selection to persistence
      await _saveSettings();
      // Reload chart data with new device
      await loadChartData();
    }
  }

  /// Switches between weight and % of body weight, and remembers it.
  Future<void> setValueMode(MaxPullChartValueMode mode) async {
    if (state.valueMode == mode) return;
    state = state.copyWith(valueMode: mode);
    await _settingsDataSource?.saveValueMode(mode);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<void> applySettingsAndReload({
    required MaxPullDateRange dateRange,
  }) async {
    state = state.copyWith(
      selectedDateRange: dateRange,
    );

    // Save settings to local storage
    await _saveSettings();

    await loadChartData();
  }

  Future<void> _saveSettings() async {
    if (_settingsDataSource == null) return;

    try {
      await _settingsDataSource!.saveDateRange(state.selectedDateRange);
      await _settingsDataSource!.saveSelectedDevice(state.selectedDeviceId);
    } catch (e) {
      // Silently fail if settings cannot be saved
    }
  }
}
