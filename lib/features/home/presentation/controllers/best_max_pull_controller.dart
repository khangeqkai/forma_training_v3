import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/best_max_pull_stats_entity.dart';
import '../providers/best_max_pull_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

part 'best_max_pull_controller.g.dart';

@riverpod
class BestMaxPullController extends _$BestMaxPullController {
  @override
  AsyncValue<BestMaxPullStatsEntity?> build() {
    return const AsyncValue.data(null);
  }

  /// Load best max pull stats up to a specific date
  Future<void> loadBestStats({DateTime? upToDate}) async {
    print('[BestMaxPullController] loadBestStats called with date: $upToDate');
    final user = ref.read(currentUserProvider);
    if (user == null) {
      print('[BestMaxPullController] No user, returning null');
      state = const AsyncValue.data(null);
      return;
    }

    print('[BestMaxPullController] Setting loading state for user: ${user.id}');
    state = const AsyncValue.loading();

    try {
      final useCase = ref.read(getBestMaxPullDataUseCaseProvider);
      print('[BestMaxPullController] Calling use case...');
      final result = await useCase.call(
        userId: user.id,
        upToDate: upToDate,
      );

      result.fold(
        (failure) {
          print('[BestMaxPullController] ERROR: ${failure.message}');
          state = AsyncValue.error(
            failure.message,
            StackTrace.current,
          );
        },
        (stats) {
          print('[BestMaxPullController] SUCCESS: Got stats - left: ${stats?.bestLeftHand}, right: ${stats?.bestRightHand}');
          state = AsyncValue.data(stats);
        },
      );
    } catch (e, stackTrace) {
      print('[BestMaxPullController] EXCEPTION: $e');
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