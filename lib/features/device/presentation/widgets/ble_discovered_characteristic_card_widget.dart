import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';
import '../controllers/ble_testing_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../../../../core/constants/app_strings.dart';
import '../device_strings.dart';
import '../../../../core/services/snackbar_service.dart';
import '../../../../core/widgets/glass_dialog_route.dart';
import '../../../../core/widgets/tap_target.dart';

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
          color: Theme.of(context).colorScheme.outline.withValues(alpha: AppOpacity.x20),
        ),
        borderRadius: BorderRadius.circular(AppBorderRadius.sm),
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
                        padding: AppEdgeInsets.badge,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundTop,
                          borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                        ),
                        child: Text(
                          DeviceStrings.readFlag,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onPrimaryContainer,
                                  ),
                        ),
                      ),
                    if (characteristic.canRead && characteristic.canWrite)
                      const SizedBox(width: AppSpacing.xs),
                    if (characteristic.canWrite)
                      Container(
                        padding: AppEdgeInsets.badge,
                        decoration: BoxDecoration(
                          color:
                              AppColors.accent,
                          borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                        ),
                        child: Text(
                          DeviceStrings.writeFlag,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                  ),
                        ),
                      ),
                    if (characteristic.canNotify)
                      Container(
                        margin: const EdgeInsets.only(left: AppSpacing.xs),
                        padding: AppEdgeInsets.badge,
                        decoration: BoxDecoration(
                          color:
                              AppColors.disabled,
                          borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                        ),
                        child: Text(
                          DeviceStrings.notifyFlag,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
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
            const SizedBox(height: AppSpacing.xs),
            Text(
              characteristic.displayDescription,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _buildUuidRow(context, 'UUID', characteristic.uuid),
            const SizedBox(height: AppSpacing.sm),

            // Action Buttons and Value Display
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Buttons Row
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (characteristic.canRead)
                      FilledButton.icon(
                        onPressed: (!hasConnectedDevice || isReading)
                            ? null
                            : () => _readCharacteristic(ref),
                        icon: isReading
                            ? const SizedBox(
                                width: AppSpacing.md,
                                height: AppSpacing.md,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.download, size: AppIconSizes.sm),
                        label: Text(isReading ? 'Reading...' : 'Read'),
                      ),
                    if (characteristic.canWrite)
                      FilledButton.icon(
                        onPressed: (!hasConnectedDevice || isWriting)
                            ? null
                            : () => _showWriteDialog(context, ref),
                        icon: isWriting
                            ? const SizedBox(
                                width: AppSpacing.md,
                                height: AppSpacing.md,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.upload, size: AppIconSizes.sm),
                        label: Text(isWriting ? 'Writing...' : 'Write'),
                      ),
                  ],
                ),

                // Value Display
                if (currentValue != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color:
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppBorderRadius.xs),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .outline
                            .withValues(alpha: AppOpacity.x20),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DeviceStrings.value,
                          style:
                              Theme.of(context).textTheme.labelMedium?.copyWith(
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
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    width: double.infinity,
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
          ],
        ),
      ),
    );
  }

  Widget _buildUuidRow(BuildContext context, String label, String uuid) {
    return TapTarget(
      onTap: () => _copyToClipboard(context, uuid),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppBorderRadius.xs),
        ),
        child: Row(
          children: [
            Icon(
              Icons.copy,
              size: AppIconSizes.sm,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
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
    String hintText = DeviceStrings.enterValueToWrite;
    String helperText = DeviceStrings.writeFormatHelper;

    showGlassDialog(
      context: context,
      builder: (dialogContext) {
        return GlassDialog(
          child: Padding(
            padding: AppEdgeInsets.lg,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DeviceStrings.writeTo(characteristic.displayName), style: Theme.of(context).textTheme.titleLarge),
                AppSizedBox.heightMd,
                Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FormFieldSurface(
fixedHeight: false,
child: TextField(
                decoration: InputDecoration(
                  labelText: DeviceStrings.valueToWrite,
                  hintText: hintText,
                  helperText: helperText,
                  helperMaxLines: 2,
                                  ),
                maxLines: null,
                onChanged: (value) {
                  inputValue = value;
                },
              ),
),
              const SizedBox(height: AppSpacing.sm),
              Text(
                DeviceStrings.uuid(characteristic.uuid),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ],
          ),
                AppSizedBox.heightLg,
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text(AppStrings.cancel),
            ),
            AppSizedBox.widthSm,
            FilledButton(
              onPressed: () {
                if (inputValue.trim().isNotEmpty) {
                  Navigator.of(dialogContext).pop();
                  ref
                      .read(bleTestingControllerProvider.notifier)
                      .writeCharacteristic(characteristic.uuid,
                          characteristic.displayName, inputValue.trim())
                      // Shown on the card from the controller's errors
                      .catchError((Object _) {});
                }
              },
              child: const Text(DeviceStrings.write),
            ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    SnackBarService.showSuccess(context, DeviceStrings.uuidCopiedToClipboard,
        duration: const Duration(seconds: 1));
  }
}
