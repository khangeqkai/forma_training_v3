import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/best_max_pull_controller.dart';
import 'max_pull_hand_widget.dart';

class BestMaxPullWidgetsRow extends ConsumerWidget {
  static const double _cardHeight = 200;
  
  final DateTime? selectedDate;

  const BestMaxPullWidgetsRow({
    super.key,
    this.selectedDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(bestMaxPullControllerProvider);

    return SizedBox(
      height: _cardHeight, // Fixed height for the unified card
      child: statsAsync.when(
        data: (stats) => MaxPullUnifiedWidget(
          leftMaxPullValue: stats?.bestLeftHand ?? 0.0,
          rightMaxPullValue: stats?.bestRightHand ?? 0.0,
          leftMaxPullDate: stats?.bestLeftHandDate,
          rightMaxPullDate: stats?.bestRightHandDate,
          leftDeviceName: stats?.bestLeftHandDeviceName,
          rightDeviceName: stats?.bestRightHandDeviceName,
          isLoading: false,
        ),
        loading: () => const MaxPullUnifiedWidget(
          leftMaxPullValue: 0.0,
          rightMaxPullValue: 0.0,
          isLoading: true,
        ),
        error: (error, stack) => const MaxPullUnifiedWidget(
          leftMaxPullValue: 0.0,
          rightMaxPullValue: 0.0,
          isLoading: false,
        ),
      ),
    );
  }
}