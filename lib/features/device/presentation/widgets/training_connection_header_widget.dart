import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/training_session_entity.dart';
import '../controllers/training_mode_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';
import '../../../../core/widgets/tap_target.dart';

class TrainingConnectionHeaderWidget extends ConsumerWidget {
  final bool hasConnectedDevice;
  final List<dynamic> connectedDevices;
  final TrainingModeState trainingState;

  const TrainingConnectionHeaderWidget({
    super.key,
    required this.hasConnectedDevice,
    required this.connectedDevices,
    required this.trainingState,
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
                    Icon(
                      Icons.fitness_center,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        DeviceStrings.trainingTestMode,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    // Connection Status
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: hasConnectedDevice && trainingState.isConnected
                            ? AppColors.backgroundTop
                            : Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            hasConnectedDevice && trainingState.isConnected
                                ? Icons.bluetooth_connected
                                : Icons.bluetooth_disabled,
                            size: AppIconSizes.sm,
                            color:
                                hasConnectedDevice && trainingState.isConnected
                                    ? Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer
                                    : Theme.of(context)
                                        .colorScheme
                                        .onErrorContainer,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            hasConnectedDevice && trainingState.isConnected
                                ? 'Ready'
                                : 'Not Ready',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: hasConnectedDevice &&
                                          trainingState.isConnected
                                      ? Theme.of(context)
                                          .colorScheme
                                          .onPrimaryContainer
                                      : Theme.of(context)
                                          .colorScheme
                                          .onErrorContainer,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  DeviceStrings.trainingTestDescription,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                      ),
                      child: Text(
                        DeviceStrings.debugModeOnly,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                            ),
                      ),
                    ),
                    if (hasConnectedDevice)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color:
                              AppColors.accent,
                          borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                        ),
                        child: Text(
                          DeviceStrings.deviceNamed(connectedDevices.first.name),
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                  ),
                        ),
                      ),
                    if (trainingState.hasCharacteristics)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color:
                              AppColors.disabled,
                          borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                        ),
                        child: Text(
                          DeviceStrings.trainingReady,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onTertiaryContainer,
                                  ),
                        ),
                      ),
                    // Debug: Show current training state
                    Consumer(
                      builder: (context, ref, child) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                        ),
                        child: Text(
                          DeviceStrings.debugConnection(trainingState.isConnected, trainingState.hasCharacteristics),
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ),
                    ),
                    // Manual retry button for debugging
                    Consumer(
                      builder: (context, ref, child) => TapTarget(
                        onTap: hasConnectedDevice
                            ? () {
                                ref
                                    .read(
                                        trainingModeControllerProvider.notifier)
                                    .initializeWithDevice(
                                        connectedDevices.first.id);
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                          decoration: BoxDecoration(
                            color:
                                AppColors.backgroundTop,
                            borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                          ),
                          child: Text(
                            DeviceStrings.retryInit,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onPrimaryContainer,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
);
  }
}
