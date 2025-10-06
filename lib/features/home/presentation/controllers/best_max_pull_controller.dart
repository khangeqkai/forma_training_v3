import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/best_max_pull_stats_entity.dart';
import '../providers/best_max_pull_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

part 'best_max_pull_controller.g.dart';

@riverpod
class BestMaxPullController extends _$BestMaxPullController {
  @override
  AsyncValue<BestMaxPullStatsEntity?> build() {
    // Auto-load data when controller is built
    Future.microtask(() => loadBestStats(upToDate: null));
    return const AsyncValue.data(null);
  }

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

  /// Refresh the current stats
  Future<void> refresh() async {
    final currentStats = state.valueOrNull;
    final upToDate = currentStats?.dateFilter;
    await loadBestStats(upToDate: upToDate);
  }
}