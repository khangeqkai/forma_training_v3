import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui'; // For ImageFilter
import '../../../../core/services/snackbar_service.dart';
import '../../../../core/theme/gradients.dart';
import '../../../device/presentation/controllers/training_mode_controller.dart';
import '../../../device/presentation/controllers/training_link_controller.dart';
import '../../../device/domain/entities/training_session_entity.dart';
import '../../../../core/theme/app_theme.dart';

class HandSelectionWidget extends ConsumerWidget {
  const HandSelectionWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    final hasData = trainingState.currentSession?.currentValue != null;
    
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      opacity: hasData ? 1.0 : 0.0, // Fade based on data availability
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate half width of the available space (matching KG container)
          final containerWidth = constraints.maxWidth / 2;
          final containerHeight = ResponsiveUtils.responsiveSpacing(context, AppComponentSizes.handContainer);
          
          return Row(
            children: [
              // Left Container (L) - Half width of KG container
              _buildHandContainer(
                context: context,
                ref: ref,
                containerWidth: containerWidth,
                containerHeight: containerHeight,
                hand: HandSelection.left,
                label: 'L',
                alignment: Alignment.topLeft,
                padding: const EdgeInsets.only(left: AppSpacing.md, top: AppSpacing.sm),
              ),
              
              // Right Container (R) - Half width of KG container
              _buildHandContainer(
                context: context,
                ref: ref,
                containerWidth: containerWidth,
                containerHeight: containerHeight,
                hand: HandSelection.right,
                label: 'R',
                alignment: Alignment.topRight,
                padding: const EdgeInsets.only(right: AppSpacing.md, top: AppSpacing.sm),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHandContainer({
    required BuildContext context,
    required WidgetRef ref,
    required double containerWidth,
    required double containerHeight,
    required HandSelection hand,
    required String label,
    required Alignment alignment,
    required EdgeInsets padding,
  }) {
    final trainingState = ref.watch(trainingModeControllerProvider);
    final isSelected = trainingState.selectedHand == hand;
    final currentValue = trainingState.currentSession?.currentValue ?? 0.0;
    // The last reading is stale once the session is paused or its device
    // link has a problem: nobody is known to be pulling then.
    final readingIsLive = !trainingState.isBackgroundPaused &&
        !ref.watch(
            trainingLinkControllerProvider.select((link) => link.hasProblem));
    final isForceHigh = readingIsLive && currentValue > 5.0;
    
    return GestureDetector(
      onTap: () {
        if (isForceHigh && !isSelected) {
          // Show snackbar when trying to swap while force is above 5kg
          SnackBarService.showWarning(
            context,
            'Drop to below 5kg',
          );
          return;
        }
        ref.read(trainingModeControllerProvider.notifier).selectHand(hand);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: containerWidth,
        height: containerHeight,
        transform: Matrix4.diagonal3Values(
          isSelected ? 1.0 : 0.98,
          isSelected ? 1.0 : 0.98,
          1.0,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
          gradient: isSelected ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.gold500.withValues(alpha: 0.0),
              AppColors.gold500.withValues(alpha: AppOpacity.x15),
              AppColors.gold500.withValues(alpha: AppOpacity.x30),
            ],
            stops: AppGradients.handSelectionStops,
          ) : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
          child: isSelected ? BackdropFilter(
            filter: ImageFilter.blur(sigmaX: AppBlur.handSelection, sigmaY: AppBlur.handSelection),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(AppBorderRadius.lg),
              ),
              padding: padding,
              alignment: alignment,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ) ?? const TextStyle(),
                child: Text(label),
              ),
            ),
          ) : Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppBorderRadius.lg),
            ),
            padding: padding,
            alignment: alignment,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: isSelected ? 1.0 : AppOpacity.disabled),
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
              ) ?? const TextStyle(),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }

}