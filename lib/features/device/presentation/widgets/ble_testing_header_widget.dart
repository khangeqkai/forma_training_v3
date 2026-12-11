import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/ble_testing_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';
import '../../../../core/widgets/tap_target.dart';

class BleTestingHeaderWidget extends ConsumerWidget {
  /// Widest the connected device name may grow before it truncates.
  static const double _deviceNameMaxWidth = 152;

  final bool hasConnectedDevice;
  final bool hasTestingDevice;
  final List<dynamic> connectedDevices;

  const BleTestingHeaderWidget({
    super.key,
    required this.hasConnectedDevice,
    required this.hasTestingDevice,
    required this.connectedDevices,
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
                      Icons.developer_mode,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        DeviceStrings.bleTestingInterface,
                        style: Theme.of(context).textTheme.headlineSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Connection Status Indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: hasConnectedDevice
                            ? AppColors.backgroundTop
                            : Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            hasConnectedDevice
                                ? Icons.bluetooth_connected
                                : Icons.bluetooth_disabled,
                            size: AppIconSizes.sm,
                            color: hasConnectedDevice
                                ? Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer
                                : Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            hasConnectedDevice ? 'Connected' : 'No Device',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: hasConnectedDevice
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
                  DeviceStrings.bleTestingDescription,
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
                        DeviceStrings.developmentOnly,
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
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: _deviceNameMaxWidth),
                          child: Text(
                            DeviceStrings.deviceNamed(connectedDevices.first.name),
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    if (connectedDevices.isNotEmpty && !hasTestingDevice)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color:
                              AppColors.disabled,
                          borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                        ),
                        child: Text(
                          DeviceStrings.initializing,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onTertiaryContainer,
                                  ),
                        ),
                      ),
                    if (connectedDevices.isNotEmpty)
                      TapTarget(
                        onTap: () {
                          ref
                              .read(bleTestingControllerProvider.notifier)
                              .checkInitializationStatus();
                          ref
                              .read(bleTestingControllerProvider.notifier)
                              .initializeWithDevice(connectedDevices.first.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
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
                                      .onSurface,
                                ),
                          ),
                        ),
                      ),
                  ],
                ),

                // No Device Warning
                if (connectedDevices.isEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .errorContainer
                          .withValues(alpha: AppOpacity.x30),
                      borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .error
                            .withValues(alpha: AppOpacity.x50),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning,
                          color: Theme.of(context).colorScheme.error,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DeviceStrings.noDeviceConnected,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.error,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                DeviceStrings.connectDeviceForBleTesting,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onErrorContainer,
                                    ),
                              ),
                            ],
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
