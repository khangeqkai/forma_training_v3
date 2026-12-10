import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/firmware_entity.dart';
import '../controllers/ota_controller.dart';
import '../providers/device_providers.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/constants/app_strings.dart';
import '../device_strings.dart';
import '../../../../core/services/snackbar_service.dart';

class FirmwareUpdateCard extends ConsumerStatefulWidget {
  final BluetoothDevice? connectedDevice;
  final String? currentFirmwareVersion;

  /// The device's firmware version was read and could not be obtained. With
  /// no version the card lists no update: it can't tell which are newer.
  final bool currentVersionUnreadable;
  final String? hardwareVersion;

  const FirmwareUpdateCard({
    super.key,
    this.connectedDevice,
    this.currentFirmwareVersion,
    this.currentVersionUnreadable = false,
    this.hardwareVersion,
  });

  @override
  ConsumerState<FirmwareUpdateCard> createState() => _FirmwareUpdateCardState();
}

class _FirmwareUpdateCardState extends ConsumerState<FirmwareUpdateCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadFirmware();
    });
  }

  @override
  void didUpdateWidget(FirmwareUpdateCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The list depends on the version on the device: load it when the version
    // becomes known or changes.
    if (oldWidget.currentFirmwareVersion != widget.currentFirmwareVersion) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadFirmware();
      });
    }
  }

  /// Loads the updates newer than the device's version; waits for the version.
  void _loadFirmware() {
    final version = widget.currentFirmwareVersion;
    if (version == null) return;
    ref.read(otaControllerProvider.notifier).loadAvailableFirmware(
          currentVersion: version,
          hardwareVersion: widget.hardwareVersion,
          stableOnly: true,
        );
  }

  @override
  Widget build(BuildContext context) {
    final otaState = ref.watch(otaControllerProvider);
    final theme = Theme.of(context);
    
    return GlassCard(
style: GlassCardStyle.tinted,
borderRadius: AppBorderRadius.lg,
padding: AppEdgeInsets.lg,
child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(theme),
                AppSizedBox.heightMd,
                
                // Content based on state
                if (widget.currentFirmwareVersion == null)
                  widget.currentVersionUnreadable
                      ? _buildErrorState(
                          theme, DeviceStrings.firmwareVersionUnreadable)
                      : _buildLoadingState(
                          theme, DeviceStrings.readingFirmwareVersion)
                else if (otaState.isLoadingFirmware)
                  _buildLoadingState(theme, DeviceStrings.loadingFirmwareUpdates)
                else if (otaState.hasError)
                  _buildErrorState(theme, otaState.error!)
                else if (otaState.availableFirmware.isEmpty)
                  _buildNoUpdatesState(theme)
                else
                  _buildFirmwareList(theme, otaState),
              ],
            ),
);
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Icon(
          Icons.system_update,
          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
          color: theme.colorScheme.primary,
        ),
        AppSizedBox.widthMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DeviceStrings.firmwareUpdates,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              if (widget.currentFirmwareVersion != null)
                Text(
                  DeviceStrings.currentFirmware(widget.currentFirmwareVersion),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.refresh,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
          ),
          onPressed: widget.currentFirmwareVersion == null
              ? null
              : _loadFirmware,
        ),
      ],
    );
  }

  Widget _buildLoadingState(ThemeData theme, String message) {
    return Center(
      child: Column(
        children: [
          CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
          AppSizedBox.heightMd,
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, String error) {
    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: AppBorderRadii.sm,
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: theme.colorScheme.error,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
          ),
          AppSizedBox.widthSm,
          Expanded(
            child: Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoUpdatesState(ThemeData theme) {
    return Center(
      child: Column(
        children: [
          Icon(
            Icons.check_circle_outline,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xl),
            color: theme.colorScheme.primary,
          ),
          AppSizedBox.heightMd,
          Text(
            DeviceStrings.firmwareUpToDate,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          AppSizedBox.heightSm,
          Text(
            DeviceStrings.noUpdatesAvailable,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFirmwareList(ThemeData theme, OtaControllerState state) {
    return Column(
      children: state.availableFirmware
          .map((firmware) => _buildFirmwareItem(theme, state, firmware))
          .toList(),
    );
  }

  Widget _buildFirmwareItem(
    ThemeData theme,
    OtaControllerState state,
    FirmwareEntity firmware,
  ) {
    final isSelected = state.selectedFirmware?.id == firmware.id;
    final isDownloading = state.isDownloadingFirmware && isSelected;
    // Allow selection even if connectedDevice is null - we'll get it when needed
    final canUpdate = !state.isOtaInProgress;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.backgroundTop.withValues(alpha: AppOpacity.x30)
            : theme.colorScheme.surface.withValues(alpha: AppOpacity.x10),
        borderRadius: AppBorderRadii.sm,
        border: Border.all(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline.withValues(alpha: AppOpacity.x20),
          width: isSelected ? 2.0 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DeviceStrings.version(firmware.version),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    AppSizedBox.heightXs,
                    Text(
                      firmware.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: AppOpacity.x70),
                      ),
                    ),
                  ],
                ),
              ),
              _buildFirmwareTypeBadge(theme, firmware),
            ],
          ),
          AppSizedBox.heightSm,
          _buildFirmwareInfo(theme, firmware),
          AppSizedBox.heightMd,
          _buildActionButtons(theme, state, firmware, canUpdate, isDownloading),
        ],
      ),
    );
  }

  Widget _buildFirmwareTypeBadge(ThemeData theme, FirmwareEntity firmware) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: firmware.isStable
            ? theme.colorScheme.primary.withValues(alpha: AppOpacity.x10)
            : AppColors.backgroundBottom.withValues(alpha: AppOpacity.x10),
        borderRadius: AppBorderRadii.sm,
      ),
      child: Text(
        firmware.firmwareType,
        style: theme.textTheme.labelMedium?.copyWith(
          color: firmware.isStable
              ? theme.colorScheme.primary
              : AppColors.backgroundBottom,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildFirmwareInfo(ThemeData theme, FirmwareEntity firmware) {
    // Show "~1.0 MB" until we know the actual size
    final sizeText = firmware.fileSize == 1024 * 1024 
        ? '~1.0 MB' 
        : firmware.fileSizeFormatted;
    
    return Row(
      children: [
        _buildInfoChip(theme, Icons.storage, sizeText),
        AppSizedBox.widthSm,
        _buildInfoChip(theme, Icons.calendar_today, 
            '${firmware.releaseDate.day}/${firmware.releaseDate.month}/${firmware.releaseDate.year}'),
        if (firmware.isRecent) ...[
          AppSizedBox.widthSm,
          _buildInfoChip(theme, Icons.new_releases, 'New', 
              color: AppColors.backgroundBottom),
        ],
      ],
    );
  }

  Widget _buildInfoChip(ThemeData theme, IconData icon, String text, {Color? color}) {
    return Container(
      padding: AppEdgeInsets.badge,
      decoration: BoxDecoration(
        color: (color ?? theme.colorScheme.outline).withValues(alpha: AppOpacity.x10),
        borderRadius: AppBorderRadii.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: AppIconSizes.sm,
            color: color ?? theme.colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color ?? theme.colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    ThemeData theme,
    OtaControllerState state,
    FirmwareEntity firmware,
    bool canUpdate,
    bool isDownloading,
  ) {
    final isSelected = state.selectedFirmware?.id == firmware.id;
    final hasDownloaded = state.downloadedFirmwareData != null && isSelected;

    return Row(
      children: [
        if (!isSelected)
          Expanded(
            child: OutlinedButton(
              onPressed: canUpdate ? () => _selectFirmware(firmware) : null,
              child: const Text(DeviceStrings.select),
            ),
          )
        else if (!hasDownloaded)
          Expanded(
            child: FilledButton(
              onPressed: isDownloading ? null : () => _downloadFirmware(),
              child: isDownloading
                  ? const SizedBox(
                      width: AppSpacing.md,
                      height: AppSpacing.md,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(DeviceStrings.download),
            ),
          )
        else
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: state.canStartOta ? () => _startUpdate() : null,
                    child: const Text(DeviceStrings.updateDevice),
                  ),
                ),
                AppSizedBox.widthSm,
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _deselectFirmware(),
                    child: const Text(AppStrings.cancel),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _selectFirmware(FirmwareEntity firmware) {
    ref.read(otaControllerProvider.notifier).selectFirmware(firmware);
  }

  void _downloadFirmware() {
    ref.read(otaControllerProvider.notifier).downloadSelectedFirmware();
  }

  void _startUpdate() async {
    try {
    // Try to get BluetoothDevice from current connected devices
    BluetoothDevice? device = widget.connectedDevice;
    
    // If widget.connectedDevice is null, try to get it using the use case
    if (device == null) {
      var reported = false; // the reason was already shown
      final useCase = ref.read(getConnectedBluetoothDevicesUseCaseProvider);
      final result = await useCase();
      
      result.fold(
        (failure) {
          reported = true;
          if (mounted) {
            SnackBarService.showError(context,
                DeviceStrings.failedToGetConnectedDevices(failure.message));
          }
        },
        (connectedDevices) {
          if (connectedDevices.length > 1) {
            // Never flash a guessed device: the user disconnects the others
            reported = true;
            if (mounted) {
              SnackBarService.showWarning(context,
                  DeviceStrings.severalDevicesForUpdate(connectedDevices.length));
            }
            return;
          }
          device = connectedDevices.firstOrNull;
        },
      );
      if (reported) return;
    }
    
    if (device != null) {
      final controller = ref.read(otaControllerProvider.notifier);
      await controller.startOtaUpdate(device!);
    } else {
      if (mounted) {
        SnackBarService.showWarning(context, DeviceStrings.noConnectedDeviceFound);
      }
    }
    } catch (e) {
      rethrow;
    }
  }

  void _deselectFirmware() {
    ref.read(otaControllerProvider.notifier).resetOtaState();
  }
}