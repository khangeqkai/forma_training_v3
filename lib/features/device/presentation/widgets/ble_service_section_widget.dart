import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:ui';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/colors.dart';
import 'ble_characteristic_card_widget.dart';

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
            // Service Header
            Row(
              children: [
                Icon(
                  Icons.memory,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${characteristics.length} characteristics',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),

            // Service UUID
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.api,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Service UUID: ',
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
            const SizedBox(height: 16),

            // Characteristics
            Column(
              children: characteristics
                  .map((characteristic) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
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
          ),
        ),
      ),
    );
  }
}
