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
      _settingsDataSource = await ref.read(maxPullChartSettingsDataSourceProvider.future);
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

      // Load saved device IDs
      final savedDeviceIds = _settingsDataSource!.loadSelectedDevices();
      if (savedDeviceIds.isNotEmpty) {
        // Filter to only include device IDs that still exist
        final validDeviceIds = savedDeviceIds.where((id) =>
          state.availableDevices.any((device) => device.id == id)
        ).toList();

        if (validDeviceIds.isNotEmpty) {
          state = state.copyWith(selectedDeviceIds: validDeviceIds);
          // Auto-load chart data if we have saved selections
          await loadChartData();
        }
      }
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

    if (state.selectedDeviceIds.isEmpty) {
      // Clear chart if no devices selected
      state = state.copyWith(chartData: null);
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final chartData = await _getChartDataUseCase.execute(
        userId: currentUser.id,
        dateRange: state.selectedDateRange,
        deviceIds: state.selectedDeviceIds,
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

  void toggleDeviceSelection(String deviceId) {
    final currentSelection = List<String>.from(state.selectedDeviceIds);

    if (currentSelection.contains(deviceId)) {
      currentSelection.remove(deviceId);
    } else {
      currentSelection.add(deviceId);
    }

    state = state.copyWith(selectedDeviceIds: currentSelection);
  }

  void setSelectedDevices(List<String> deviceIds) {
    state = state.copyWith(selectedDeviceIds: deviceIds);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<void> applySettingsAndReload(
    MaxPullDateRange dateRange,
    List<String> deviceIds,
  ) async {
    state = state.copyWith(
      selectedDateRange: dateRange,
      selectedDeviceIds: deviceIds,
    );

    // Save settings to local storage
    await _saveSettings(dateRange, deviceIds);

    await loadChartData();
  }

  Future<void> _saveSettings(MaxPullDateRange dateRange, List<String> deviceIds) async {
    if (_settingsDataSource == null) return;

    try {
      await _settingsDataSource!.saveDateRange(dateRange);
      await _settingsDataSource!.saveSelectedDevices(deviceIds);
    } catch (e) {
      // Silently fail if settings cannot be saved
    }
  }
}