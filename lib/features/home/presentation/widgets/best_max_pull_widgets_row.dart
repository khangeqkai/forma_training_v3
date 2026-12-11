import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/best_max_pull_controller.dart';
import 'max_pull_hand_widget.dart';

class BestMaxPullWidgetsRow extends ConsumerWidget {
  const BestMaxPullWidgetsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(bestMaxPullControllerProvider);

    return statsAsync.when(
      // No stats means no device is chosen yet: the card asks for one
      // rather than showing an empty best
      data: (stats) => stats == null
          ? const MaxPullUnifiedWidget(
              leftMaxPullValue: 0.0,
              rightMaxPullValue: 0.0,
              needsDevice: true,
            )
          : MaxPullUnifiedWidget(
              leftMaxPullValue: stats.bestLeftHand,
              rightMaxPullValue: stats.bestRightHand,
              leftMaxPullDate: stats.bestLeftHandDate,
              rightMaxPullDate: stats.bestRightHandDate,
            ),
      loading: () => const MaxPullUnifiedWidget(
        leftMaxPullValue: 0.0,
        rightMaxPullValue: 0.0,
        isLoading: true,
      ),
      error: (error, stack) => MaxPullUnifiedWidget(
        leftMaxPullValue: 0.0,
        rightMaxPullValue: 0.0,
        errorMessage: '$error',
      ),
    );
  }
}
