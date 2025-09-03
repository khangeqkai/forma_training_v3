import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../../../core/theme/spacing.dart';
import '../controllers/best_max_pull_controller.dart';
import 'max_pull_hand_widget.dart';

class BestMaxPullWidgetsRow extends ConsumerWidget {
  final DateTime? selectedDate;

  const BestMaxPullWidgetsRow({
    super.key,
    this.selectedDate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(bestMaxPullControllerProvider);
    
    return Row(
      children: [
        // Left hand widget
        Expanded(
          child: statsAsync.when(
            data: (stats) => MaxPullHandWidget(
              hand: 'left',
              maxPullValue: stats?.bestLeftHand ?? 0.0,
              maxPullDate: stats?.bestLeftHandDate,
              isLoading: false,
            ),
            loading: () => const MaxPullHandWidget(
              hand: 'left',
              maxPullValue: 0.0,
              isLoading: true,
            ),
            error: (error, stack) => const MaxPullHandWidget(
              hand: 'left',
              maxPullValue: 0.0,
              isLoading: false,
            ),
          ),
        ),
        
        // 8px spacing between widgets
        SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
        
        // Right hand widget
        Expanded(
          child: statsAsync.when(
            data: (stats) => MaxPullHandWidget(
              hand: 'right',
              maxPullValue: stats?.bestRightHand ?? 0.0,
              maxPullDate: stats?.bestRightHandDate,
              isLoading: false,
            ),
            loading: () => const MaxPullHandWidget(
              hand: 'right',
              maxPullValue: 0.0,
              isLoading: true,
            ),
            error: (error, stack) => const MaxPullHandWidget(
              hand: 'right',
              maxPullValue: 0.0,
              isLoading: false,
            ),
          ),
        ),
      ],
    );
  }
}