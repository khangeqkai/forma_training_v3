import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../states/max_pull_chart_state.dart';
import '../../domain/entities/max_pull_chart_data_entity.dart';
import '../../domain/usecases/get_max_pull_chart_data_usecase.dart';
import '../../domain/usecases/get_user_training_devices_usecase.dart';
import '../../data/datasources/max_pull_chart_settings_datasource.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/max_pull_chart_providers.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'max_pull_chart_controller.g.dart';

@riverpod
class MaxPullChartController extends _$MaxPullChartController {
  // Read when used: build() runs again on the same instance after the first
  // sync, so nothing here may be assigned once in build().
  GetMaxPullChartDataUseCase get _getChartDataUseCase =>
      ref.read(getMaxPullChartDataUseCaseProvider);
  GetUserTrainingDevicesUseCase get _getDevicesUseCase =>
      ref.read(getUserTrainingDevicesUseCaseProvider);
  MaxPullChartSettingsDataSource? _settingsDataSource;

  @override
  MaxPullChartState build() {
    // Built (and loaded) again once the first sync has brought the data
    ref.watch(firstSyncProvider);

    // Load initial data when controller is built
    Future.microtask(() => _initialize());

    return const MaxPullChartState();
  }

  Future<void> _initialize() async {
    try {
      _settingsDataSource =
          await ref.read(maxPullChartSettingsDataSourceProvider.future);
    } catch (e) {
      state = state.copyWith(error: 'Chart settings could not be read: $e');
      return;
    }

    await loadAvailableDevices();
    await _loadSavedSettings();
  }

  /// The saved range, value mode and device. A saved device that no longer
  /// exists is not replaced by a guess: the chart asks for one.
  Future<void> _loadSavedSettings() async {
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
        deviceToSelect = savedDeviceId;
      }

      state = state.copyWith(selectedDeviceId: deviceToSelect);
    } catch (e) {
      state = state.copyWith(error: 'Chart settings could not be read: $e');
      return;
    }
    await loadChartData();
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

  /// Counts loads; only the latest one may set the state (a slow answer for
  /// the previous device or range would otherwise replace the current one).
  int _loadToken = 0;

  Future<void> loadChartData() async {
    final token = ++_loadToken;
    final currentUser = ref.read(currentUserProvider);
    // Any load still running is stale now, so this one ends the loading
    if (currentUser == null) {
      state = state.copyWith(isLoading: false);
      return;
    }

    if (state.selectedDeviceId == null) {
      // Clear chart if no device selected
      state = state.copyWith(chartData: null, isLoading: false);
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final chartData = await _getChartDataUseCase.execute(
        userId: currentUser.id,
        dateRange: state.selectedDateRange,
        deviceIds: [state.selectedDeviceId!], // Single device as list
      );
      if (token != _loadToken) return;

      state = state.copyWith(
        chartData: chartData,
        isLoading: false,
      );
    } catch (e) {
      if (token != _loadToken) return;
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
      // Load first: loading clears the error, and a save error must stay
      await loadChartData();
      await _saveSettings();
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

    // Load first: loading clears the error, and a save error must stay
    await loadChartData();
    await _saveSettings();
  }

  /// A failure is shown: the choice applies now but won't be remembered.
  Future<void> _saveSettings() async {
    final settings = _settingsDataSource;
    if (settings == null) return; // could not be read; already reported
    try {
      await settings.saveDateRange(state.selectedDateRange);
      await settings.saveSelectedDevice(state.selectedDeviceId);
    } catch (e) {
      state = state.copyWith(error: 'Your chart settings could not be saved: $e');
    }
  }
}
