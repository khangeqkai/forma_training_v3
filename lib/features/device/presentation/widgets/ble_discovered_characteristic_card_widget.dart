import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';
import '../controllers/ble_testing_controller.dart';

class BleDiscoveredCharacteristicCardWidget extends ConsumerWidget {
  final DiscoveredCharacteristicEntity characteristic;
  final bool hasConnectedDevice;

  const BleDiscoveredCharacteristicCardWidget({
    super.key,
    required this.characteristic,
    required this.hasConnectedDevice,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testingState = ref.watch(bleTestingControllerProvider);
    final isReading = testingState.readingStates[characteristic.uuid] ?? false;
    final isWriting = testingState.writingStates[characteristic.uuid] ?? false;
    final currentValue = testingState.characteristicValues[characteristic.uuid];
    final operationError = testingState.operationErrors[characteristic.uuid];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: AppEdgeInsets.sm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Characteristic Name and Capabilities
            Row(
              children: [
                Expanded(
                  child: Text(
                    characteristic.displayName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                Row(
                  children: [
                    if (characteristic.canRead)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'R',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer,
                                  ),
                        ),
                      ),
                    if (characteristic.canRead && characteristic.canWrite)
                      const SizedBox(width: 4),
                    if (characteristic.canWrite)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'W',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSecondaryContainer,
                                  ),
                        ),
                      ),
                    if (characteristic.canNotify)
                      Container(
                        margin: const EdgeInsets.only(left: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).colorScheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'N',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onTertiaryContainer,
                                  ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              characteristic.displayDescription,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            _buildUuidRow(context, 'UUID', characteristic.uuid),
            const SizedBox(height: 12),

            // Action Buttons and Value Display
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Buttons Row
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (characteristic.canRead)
                      ElevatedButton.icon(
                        onPressed: (!hasConnectedDevice || isReading)
                            ? null
                            : () => _readCharacteristic(ref),
                        icon: isReading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.download, size: 16),
                        label: Text(isReading ? 'Reading...' : 'Read'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(80, 32),
                        ),
                      ),
                    if (characteristic.canWrite)
                      ElevatedButton.icon(
                        onPressed: (!hasConnectedDevice || isWriting)
                            ? null
                            : () => _showWriteDialog(context, ref),
                        icon: isWriting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.upload, size: 16),
                        label: Text(isWriting ? 'Writing...' : 'Write'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(80, 32),
                        ),
                      ),
                  ],
                ),

                // Value Display
                if (currentValue != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .outline
                            .withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Value:',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          currentValue,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontFamily: 'monospace',
                              ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Error Display
                if (operationError != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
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
                            operationError,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onErrorContainer,
                                    ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            // Clear the error for this characteristic
                            ref
                                .read(bleTestingControllerProvider.notifier)
                                .clearStates();
                          },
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
          ],
        ),
      ),
    );
  }

  Widget _buildUuidRow(BuildContext context, String label, String uuid) {
    return GestureDetector(
      onTap: () => _copyToClipboard(context, uuid),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(
              Icons.copy,
              size: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              '$label: ',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            Expanded(
              child: Text(
                uuid,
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
    );
  }

  void _readCharacteristic(WidgetRef ref) {
    ref
        .read(bleTestingControllerProvider.notifier)
        .readCharacteristic(characteristic.uuid, characteristic.displayName);
  }

  void _showWriteDialog(BuildContext context, WidgetRef ref) {
    String inputValue = '';
    String hintText = 'Enter value to write';
    String helperText = 'Format depends on characteristic type';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Write to ${characteristic.displayName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Value to write',
                  hintText: hintText,
                  helperText: helperText,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
                maxLines: null,
                onChanged: (value) {
                  inputValue = value;
                },
              ),
              const SizedBox(height: 8),
              Text(
                'UUID: ${characteristic.uuid}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (inputValue.trim().isNotEmpty) {
                  Navigator.of(dialogContext).pop();
                  ref
                      .read(bleTestingControllerProvider.notifier)
                      .writeCharacteristic(characteristic.uuid,
                          characteristic.displayName, inputValue.trim());
                }
              },
              child: const Text('Write'),
            ),
          ],
        );
      },
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('UUID copied to clipboard'),
        duration: Duration(seconds: 1),
      ),
    );
  }
}
