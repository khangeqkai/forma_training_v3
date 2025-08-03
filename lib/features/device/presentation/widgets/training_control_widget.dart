import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/responsive_helpers.dart';
import '../../domain/entities/training_session_entity.dart';
import '../controllers/training_mode_controller.dart';

class TrainingControlWidget extends ConsumerWidget {
  final TrainingModeState trainingState;
  final String deviceId;

  const TrainingControlWidget({
    super.key,
    required this.trainingState,
    required this.deviceId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: AppEdgeInsets.md,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.play_circle,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Training Control',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Control Buttons
                Row(
                  children: [
                    // Start Training Button
                    Expanded(
                      child: SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(context, 48),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(
                              ResponsiveUtils.responsiveBorderRadius(context, 12),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                ResponsiveUtils.responsiveBorderRadius(context, 12),
                              ),
                              onTap: trainingState.isTrainingActive ||
                                      trainingState.isStarting ||
                                      !trainingState.hasCharacteristics
                                  ? null
                                  : () => ref
                                      .read(trainingModeControllerProvider.notifier)
                                      .startTrainingMode(deviceId),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    trainingState.isStarting
                                        ? SizedBox(
                                            width: ResponsiveUtils.responsiveIconSize(context, 16),
                                            height: ResponsiveUtils.responsiveIconSize(context, 16),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                Theme.of(context).colorScheme.onSurface,
                                              ),
                                            ),
                                          )
                                        : Icon(
                                            Icons.play_arrow,
                                            size: ResponsiveUtils.responsiveIconSize(context, 16),
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 8)),
                                    Text(
                                      trainingState.isStarting ? 'Starting...' : 'Start Training',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                                                 ResponsiveUtils.responsiveFontScale(context),
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 12)),
                    
                    // Stop Training Button
                    Expanded(
                      child: SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(context, 48),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(
                              ResponsiveUtils.responsiveBorderRadius(context, 12),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                ResponsiveUtils.responsiveBorderRadius(context, 12),
                              ),
                              onTap: !trainingState.isTrainingActive ||
                                      trainingState.isStopping
                                  ? null
                                  : () => ref
                                      .read(trainingModeControllerProvider.notifier)
                                      .stopTrainingMode(),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    trainingState.isStopping
                                        ? SizedBox(
                                            width: ResponsiveUtils.responsiveIconSize(context, 16),
                                            height: ResponsiveUtils.responsiveIconSize(context, 16),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                Theme.of(context).colorScheme.onSurface,
                                              ),
                                            ),
                                          )
                                        : Icon(
                                            Icons.stop,
                                            size: ResponsiveUtils.responsiveIconSize(context, 16),
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 8)),
                                    Text(
                                      trainingState.isStopping ? 'Stopping...' : 'Stop Training',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: Theme.of(context).textTheme.bodyMedium!.fontSize! * 
                                                 ResponsiveUtils.responsiveFontScale(context),
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Training Status
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: trainingState.isTrainingActive
                        ? Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withValues(alpha: 0.3)
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        trainingState.isTrainingActive
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: trainingState.isTrainingActive
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        trainingState.isTrainingActive
                            ? 'Training Active'
                            : 'Training Inactive',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: trainingState.isTrainingActive
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),

                // Error Display
                if (trainingState.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 16,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            trainingState.errorMessage!,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onErrorContainer,
                                    ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => ref
                              .read(trainingModeControllerProvider.notifier)
                              .clearError(),
                          icon: Icon(
                            Icons.close,
                            size: 16,
                            color:
                                Theme.of(context).colorScheme.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
