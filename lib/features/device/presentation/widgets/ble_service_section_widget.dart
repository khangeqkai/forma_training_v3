import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ble_characteristic_card_widget.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_card.dart';
import '../device_strings.dart';

class CharacteristicInfo {
  final String uuid;
  final String name;
  final String description;
  final bool canRead;
  final bool canWrite;

  const CharacteristicInfo({
    required this.uuid,
    required this.name,
    required this.description,
    required this.canRead,
    required this.canWrite,
  });
}

class BleServiceSectionWidget extends ConsumerWidget {
  final bool hasConnectedDevice;
  final String title;
  final String description;
  final String serviceUuid;
  final List<CharacteristicInfo> characteristics;

  const BleServiceSectionWidget({
    super.key,
    required this.hasConnectedDevice,
    required this.title,
    required this.description,
    required this.serviceUuid,
    required this.characteristics,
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
            // Service Header
            Row(
              children: [
                const Icon(
                  Icons.memory,
                  color: AppColors.backgroundBottom,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                  ),
                  child: Text(
                    '${characteristics.length} characteristics',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Service UUID
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppBorderRadius.xs),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.api,
                    size: AppIconSizes.sm,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    DeviceStrings.serviceUuid,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  Expanded(
                    child: Text(
                      serviceUuid,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontFamily: 'monospace',
                            color: Theme.of(context).colorScheme.primary,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Characteristics
            Column(
              children: characteristics
                  .map((characteristic) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: BleCharacteristicCardWidget(
                          uuid: characteristic.uuid,
                          name: characteristic.name,
                          description: characteristic.description,
                          canRead: characteristic.canRead,
                          canWrite: characteristic.canWrite,
                          hasConnectedDevice: hasConnectedDevice,
                        ),
                      ))
                  .toList(),
            ),
          ],
            ),
);
  }
}
