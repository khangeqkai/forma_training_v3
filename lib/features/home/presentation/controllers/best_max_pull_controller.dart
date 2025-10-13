import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/best_max_pull_stats_entity.dart';
import '../providers/best_max_pull_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/best_max_pull_settings_datasource.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../providers/max_pull_chart_providers.dart';

part 'best_max_pull_controller.g.dart';

@riverpod
class BestMaxPullController extends _$BestMaxPullController {
  BestMaxPullSettingsDataSource? _settingsDataSource;
  List<TrainingDeviceEntity> _availableDevices = [];
  String? _selectedDeviceId;
  String? _selectedDeviceName;

  @override
  AsyncValue<BestMaxPullStatsEntity?> build() {
    // Auto-load data when controller is built
    Future.microtask(() => _initialize());
    return const AsyncValue.data(null);
  }

  Future<void> _initialize() async {
    // Initialize settings datasource
    try {
      _settingsDataSource = await ref.read(bestMaxPullSettingsDataSourceProvider.future);
    } catch (e) {
      // If settings fail to load, continue without them
    }

    await _loadAvailableDevices();
    await _loadSavedSettings();
    await loadBestStats(upToDate: null);
  }

  Future<void> _loadAvailableDevices() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    try {
      final useCase = ref.read(getUserTrainingDevicesUseCaseProvider);
      _availableDevices = await useCase.execute(currentUser.id);
    } catch (e) {
      // Failed to load devices
    }
  }

  Future<void> _loadSavedSettings() async {
    if (_settingsDataSource == null || _availableDevices.isEmpty) return;

    try {
      // Load saved device ID
      final savedDeviceId = _settingsDataSource!.loadSelectedDevice();

      if (savedDeviceId != null &&
          _availableDevices.any((device) => device.id == savedDeviceId)) {
        // Use saved device if it still exists
        final device = _availableDevices.firstWhere((d) => d.id == savedDeviceId);
        _selectedDeviceId = device.id;
        _selectedDeviceName = device.nickname;
      } else {
        // Try to find "Due True Edge" as default
        final dueDevice = _availableDevices.firstWhere(
          (device) => device.nickname.toLowerCase().contains('due') &&
                     device.nickname.toLowerCase().contains('true') &&
                     device.nickname.toLowerCase().contains('edge'),
          orElse: () => _availableDevices.first,
        );
        _selectedDeviceId = dueDevice.id;
        _selectedDeviceName = dueDevice.nickname;
      }
    } catch (e) {
      // Silently fail if settings cannot be loaded
    }
  }

  Future<void> _saveSettings() async {
    if (_settingsDataSource == null) return;

    try {
      await _settingsDataSource!.saveSelectedDevice(_selectedDeviceId);
    } catch (e) {
      // Silently fail if settings cannot be saved
    }
  }

  List<TrainingDeviceEntity> get availableDevices => _availableDevices;
  String? get selectedDeviceId => _selectedDeviceId;
  String? get selectedDeviceName => _selectedDeviceName;

  /// Load best max pull stats up to a specific date
  Future<void> loadBestStats({DateTime? upToDate}) async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = const AsyncValue.data(null);
      return;
    }

    state = const AsyncValue.loading();

    try {
      final useCase = ref.read(getBestMaxPullDataUseCaseProvider);
      final result = await useCase.call(
        userId: user.id,
        upToDate: upToDate,
        deviceId: _selectedDeviceId,
        deviceName: _selectedDeviceName,
      );

      result.fold(
        (failure) {
          state = AsyncValue.error(
            failure.message,
            StackTrace.current,
          );
        },
        (stats) {
          state = AsyncValue.data(stats);
        },
      );
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Set selected device and reload stats
  Future<void> setSelectedDevice(String? deviceId) async {
    if (_selectedDeviceId == deviceId) return;

    if (deviceId != null) {
      final device = _availableDevices.firstWhere(
        (d) => d.id == deviceId,
        orElse: () => _availableDevices.first,
      );
      _selectedDeviceId = device.id;
      _selectedDeviceName = device.nickname;
    } else {
      _selectedDeviceId = null;
      _selectedDeviceName = null;
    }

    // Save device selection to persistence
    await _saveSettings();

    // Reload stats with new device
    await loadBestStats(upToDate: null);
  }

  /// Refresh the current stats
  Future<void> refresh() async {
    final currentStats = state.valueOrNull;
    final upToDate = currentStats?.dateFilter;
    await loadBestStats(upToDate: upToDate);
  }
}