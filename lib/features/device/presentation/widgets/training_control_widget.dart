import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/training_session_entity.dart';
import '../controllers/training_mode_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';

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
    return GlassCard(
style: GlassCardStyle.tinted,
borderRadius: AppBorderRadius.lg,
padding: AppEdgeInsets.md,
child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.play_circle,
                      color: AppColors.backgroundBottom,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      DeviceStrings.trainingControl,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Control Buttons
                Row(
                  children: [
                    // Start Training Button
                    Expanded(
                      child: SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(
                              ResponsiveUtils.responsiveBorderRadius(context, 12),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.shadow.withValues(alpha: AppOpacity.x10),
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
                                      .startTrainingMode(deviceId)
                                      // Shown below from errorMessage
                                      .catchError((Object _) {}),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    trainingState.isStarting
                                        ? SizedBox(
                                            width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                                            height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                Theme.of(context).colorScheme.onSurface,
                                              ),
                                            ),
                                          )
                                        : Icon(
                                            Icons.play_arrow,
                                            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                                    Text(
                                      trainingState.isStarting ? 'Starting...' : 'Start Training',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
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
                    
                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                    
                    // Stop Training Button
                    Expanded(
                      child: SizedBox(
                        height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxl),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(
                              ResponsiveUtils.responsiveBorderRadius(context, 12),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Theme.of(context).colorScheme.shadow.withValues(alpha: AppOpacity.x10),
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
                                            width: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                                            height: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                Theme.of(context).colorScheme.onSurface,
                                              ),
                                            ),
                                          )
                                        : Icon(
                                            Icons.stop,
                                            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.sm),
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                    SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
                                    Text(
                                      trainingState.isStopping ? 'Stopping...' : 'Stop Training',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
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
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: trainingState.isTrainingActive
                        ? AppColors.backgroundTop
                            .withValues(alpha: AppOpacity.x30)
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppBorderRadius.sm),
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
                      const SizedBox(width: AppSpacing.sm),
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
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: AppIconSizes.sm,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: AppSpacing.sm),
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
                            size: AppIconSizes.sm,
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
);
  }
}
