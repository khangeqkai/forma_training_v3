import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../../core/theme/theme_provider.dart';
import '../../domain/entities/firmware_entity.dart';
import '../controllers/ota_controller.dart';
import '../providers/device_providers.dart';

class FirmwareUpdateCard extends ConsumerStatefulWidget {
  final BluetoothDevice? connectedDevice;
  final String? currentFirmwareVersion;
  final String? hardwareVersion;

  const FirmwareUpdateCard({
    super.key,
    this.connectedDevice,
    this.currentFirmwareVersion,
    this.hardwareVersion,
  });

  @override
  ConsumerState<FirmwareUpdateCard> createState() => _FirmwareUpdateCardState();
}

class _FirmwareUpdateCardState extends ConsumerState<FirmwareUpdateCard> {
  @override
  void initState() {
    super.initState();
    // Load available firmware after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(otaControllerProvider.notifier).loadAvailableFirmware(
        currentVersion: widget.currentFirmwareVersion,
        hardwareVersion: widget.hardwareVersion,
        stableOnly: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final otaState = ref.watch(otaControllerProvider);
    final theme = Theme.of(context);
    
    return ClipRRect(
      borderRadius: AppBorderRadii.card,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.glassOverlay,
            borderRadius: AppBorderRadii.card,
          ),
          child: Padding(
            padding: AppEdgeInsets.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(theme),
                AppSizedBox.heightMd,
                
                // Content based on state
                if (otaState.isLoadingFirmware)
                  _buildLoadingState(theme)
                else if (otaState.hasError)
                  _buildErrorState(theme, otaState.error!)
                else if (otaState.availableFirmware.isEmpty)
                  _buildNoUpdatesState(theme)
                else
                  _buildFirmwareList(theme, otaState),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        Icon(
          Icons.system_update,
          size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.large),
          color: theme.colorScheme.primary,
        ),
        AppSizedBox.widthMd,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Firmware Updates',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              if (widget.currentFirmwareVersion != null)
                Text(
                  'Current: ${widget.currentFirmwareVersion}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.refresh,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
          ),
          onPressed: () => _refreshFirmware(),
        ),
      ],
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: Column(
        children: [
          CircularProgressIndicator(
            color: theme.colorScheme.primary,
          ),
          AppSizedBox.heightMd,
          Text(
            'Loading firmware updates...',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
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
        borderRadius: AppBorderRadii.small,
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: theme.colorScheme.error,
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.medium),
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
            size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.xxLarge),
            color: theme.colorScheme.primary,
          ),
          AppSizedBox.heightMd,
          Text(
            'Your firmware is up to date',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          AppSizedBox.heightSm,
          Text(
            'No updates available for your device.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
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
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: isSelected
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3)
            : theme.colorScheme.surface.withValues(alpha: 0.1),
        borderRadius: AppBorderRadii.small,
        border: Border.all(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline.withValues(alpha: 0.2),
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
                      'Version ${firmware.version}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    AppSizedBox.heightXs,
                    Text(
                      firmware.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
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
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: firmware.isStable
            ? theme.colorScheme.primary.withValues(alpha: 0.1)
            : theme.colorScheme.secondary.withValues(alpha: 0.1),
        borderRadius: AppBorderRadii.small,
      ),
      child: Text(
        firmware.firmwareType,
        style: theme.textTheme.labelSmall?.copyWith(
          color: firmware.isStable
              ? theme.colorScheme.primary
              : theme.colorScheme.secondary,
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
              color: theme.colorScheme.secondary),
        ],
      ],
    );
  }

  Widget _buildInfoChip(ThemeData theme, IconData icon, String text, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: (color ?? theme.colorScheme.outline).withValues(alpha: 0.1),
        borderRadius: AppBorderRadii.small,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12.0,
            color: color ?? theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 4.0),
          Text(
            text,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color ?? theme.colorScheme.onSurface.withValues(alpha: 0.6),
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
              child: const Text('Select'),
            ),
          )
        else if (!hasDownloaded)
          Expanded(
            child: FilledButton(
              onPressed: isDownloading ? null : () => _downloadFirmware(),
              child: isDownloading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Download'),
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
                    child: const Text('Update Device'),
                  ),
                ),
                AppSizedBox.widthSm,
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _deselectFirmware(),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _refreshFirmware() {
    ref.read(otaControllerProvider.notifier).loadAvailableFirmware(
      currentVersion: widget.currentFirmwareVersion,
      hardwareVersion: widget.hardwareVersion,
      stableOnly: true,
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
      final useCase = ref.read(getConnectedBluetoothDevicesUseCaseProvider);
      final result = await useCase();
      
      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to get connected devices: ${failure.message}'),
              ),
            );
          }
          return;
        },
        (connectedDevices) {
          if (connectedDevices.isNotEmpty) {
            device = connectedDevices.first; // Use first connected device
          }
        },
      );
    }
    
    if (device != null) {
      final controller = ref.read(otaControllerProvider.notifier);
      await controller.startOtaUpdate(device!);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No connected device found. Please connect your device first.'),
          ),
        );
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