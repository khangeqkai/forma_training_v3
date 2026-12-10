import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';
import '../controllers/ble_testing_controller.dart';
import 'ble_discovered_characteristic_card_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';

class BleDiscoveredCharacteristicsWidget extends ConsumerWidget {
  final bool hasConnectedDevice;

  const BleDiscoveredCharacteristicsWidget({
    super.key,
    required this.hasConnectedDevice,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testingState = ref.watch(bleTestingControllerProvider);
    final discoveredCharacteristics = testingState.discoveredCharacteristics;

    // Group characteristics by service
    final serviceGroups = <String, List<DiscoveredCharacteristicEntity>>{};
    for (final char in discoveredCharacteristics) {
      final serviceName = char.serviceDisplayName;
      serviceGroups.putIfAbsent(serviceName, () => []).add(char);
    }

    return GlassCard(
style: GlassCardStyle.tinted,
borderRadius: AppBorderRadius.lg,
padding: AppEdgeInsets.md,
child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_fix_high,
                        color: AppColors.backgroundBottom,
                        size: AppIconSizes.md,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          DeviceStrings.discoveredCharacteristics,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      if (testingState.isDiscovering)
                        const SizedBox(
                          width: AppSpacing.md,
                          height: AppSpacing.md,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton.icon(
                        onPressed: hasConnectedDevice
                            ? () => ref
                                .read(bleTestingControllerProvider.notifier)
                                .discoverCharacteristics()
                            : null,
                        icon: const Icon(Icons.refresh, size: AppIconSizes.sm),
                        label: const Text(DeviceStrings.refresh),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    DeviceStrings.allCharacteristicsDiscovered,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),

                  if (testingState.discoveryError != null) ...[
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
                            color:
                                Theme.of(context).colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              testingState.discoveryError!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onErrorContainer,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.md),

                  // Display characteristics grouped by service
                  if (serviceGroups.isNotEmpty)
                    ...serviceGroups.entries.map((entry) {
                      final serviceName = entry.key;
                      final characteristics = entry.value;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Service Name Header
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.sm, horizontal: AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundTop
                                  .withValues(alpha: AppOpacity.x30),
                              borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.folder_open,
                                  size: AppIconSizes.sm,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    serviceName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm, vertical: 2),
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                                  ),
                                  child: Text(
                                    '${characteristics.length}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          // Characteristics in this service
                          ...characteristics.map((characteristic) => Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                child: BleDiscoveredCharacteristicCardWidget(
                                  characteristic: characteristic,
                                  hasConnectedDevice: hasConnectedDevice,
                                ),
                              )),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      );
                    })
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off,
                            size: AppIconSizes.lg,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            DeviceStrings.noCharacteristicsDiscovered,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            DeviceStrings.clickRefreshToDiscoverHint,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
);
  }
}
