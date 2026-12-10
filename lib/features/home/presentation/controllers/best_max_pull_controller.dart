import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/best_max_pull_stats_entity.dart';
import '../providers/best_max_pull_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/best_max_pull_settings_datasource.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../providers/max_pull_chart_providers.dart';
import '../../../../core/providers/first_sync_provider.dart';

part 'best_max_pull_controller.g.dart';

@riverpod
class BestMaxPullController extends _$BestMaxPullController {
  BestMaxPullSettingsDataSource? _settingsDataSource;
  List<TrainingDeviceEntity> _availableDevices = [];
  String? _selectedDeviceId;
  String? _selectedDeviceName;

  @override
  AsyncValue<BestMaxPullStatsEntity?> build() {
    // Built (and loaded) again once the first sync has brought the data
    ref.watch(firstSyncProvider);
    // Auto-load data when controller is built
    Future.microtask(() => _initialize());
    return const AsyncValue.data(null);
  }

  /// Loads the devices and the saved choice, then the stats. A failure
  /// shows as the card's error.
  Future<void> _initialize() async {
    final token = ++_loadToken;
    state = const AsyncValue.loading();
    try {
      _settingsDataSource =
          await ref.read(bestMaxPullSettingsDataSourceProvider.future);
      await _loadAvailableDevices();
      _loadSavedSelection();
    } catch (error, stackTrace) {
      if (token == _loadToken) state = AsyncValue.error(error, stackTrace);
      return;
    }
    if (token != _loadToken) return;
    await loadBestStats(upToDate: null);
  }

  Future<void> _loadAvailableDevices() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;
    final useCase = ref.read(getUserTrainingDevicesUseCaseProvider);
    _availableDevices = await useCase.execute(currentUser.id);
  }

  /// The saved device when it still exists. Otherwise none: the card asks
  /// for one, since a best across different devices means nothing.
  void _loadSavedSelection() {
    final savedDeviceId = _settingsDataSource!.loadSelectedDevice();
    final saved =
        _availableDevices.where((device) => device.id == savedDeviceId);
    _selectedDeviceId = saved.firstOrNull?.id;
    _selectedDeviceName = saved.firstOrNull?.nickname;
  }

  List<TrainingDeviceEntity> get availableDevices => _availableDevices;
  String? get selectedDeviceId => _selectedDeviceId;
  String? get selectedDeviceName => _selectedDeviceName;

  /// Counts loads; only the latest one may set the state, so a slow answer
  /// for the previous device can't replace the one for the device now shown.
  int _loadToken = 0;

  /// Load best max pull stats up to a specific date
  Future<void> loadBestStats({DateTime? upToDate}) async {
    final token = ++_loadToken;
    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = const AsyncValue.data(null);
      return;
    }

    // Nothing chosen yet: the card shows the device picker
    if (_selectedDeviceId == null) {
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
      if (token != _loadToken) return;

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
      if (token != _loadToken) return;
      state = AsyncValue.error(e, stackTrace);
    }
  }

  /// Shows [deviceId]'s best and remembers the choice. Throws when the
  /// choice could not be saved (the stats are still shown).
  Future<void> setSelectedDevice(String deviceId) async {
    if (_selectedDeviceId == deviceId) return;
    final device = _availableDevices.firstWhere(
      (d) => d.id == deviceId,
      orElse: () => throw ArgumentError('Device $deviceId is not listed'),
    );
    _selectedDeviceId = device.id;
    _selectedDeviceName = device.nickname;

    await loadBestStats(upToDate: null);
    await _settingsDataSource!.saveSelectedDevice(device.id);
  }

  /// Refresh the current stats
  Future<void> refresh() async {
    final currentStats = state.valueOrNull;
    final upToDate = currentStats?.dateFilter;
    await loadBestStats(upToDate: upToDate);
  }
}