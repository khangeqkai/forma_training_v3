import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/responsive_helpers.dart';
import '../../core/theme/spacing.dart';
import '../../core/theme/border_radius.dart';
import '../../core/theme/typography.dart';
import '../../core/theme/component_heights.dart';
import '../../core/constants/app_strings.dart' as constants;
import '../../core/theme/strings.dart' as strings;
import '../../features/device/presentation/controllers/device_controller.dart';
import '../../features/device/domain/entities/ble_device_entity.dart';
import '../../features/home/presentation/widgets/device_pairing_dialog.dart';
import 'device_disconnect_dialog.dart';

class PairDeviceButton extends ConsumerWidget {
  const PairDeviceButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSmallScreen = ResponsiveUtils.isSmallMobile(context);
    final deviceState = ref.watch(deviceControllerProvider);
    final isConnected = deviceState.connectedDevices.isNotEmpty;
    final isConnecting =
        deviceState.connectionStep == BleConnectionStep.connecting;
    final connectedDevice =
        isConnected ? deviceState.connectedDevices.first : null;

    final showLabels = !isSmallScreen || ResponsiveUtils.isTablet(context);
    final batteryText = connectedDevice?.hasBatteryLevel == true
        ? connectedDevice!.batteryLevelText
        : null;

    return Semantics(
      button: true,
      enabled: !isConnecting,
      label: _semanticsLabel(isConnecting, isConnected, batteryText),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: isConnecting
            ? null
            : () {
                if (!isConnected) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) =>
                        const DevicePairingDialog(),
                  );
                } else if (connectedDevice != null) {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) => DeviceDisconnectDialog(
                      device: connectedDevice,
                    ),
                  );
                }
              },
        child: Container(
          // Same height as the Home avatar and the two-line greeting, so
          // the header lines up whether or not the battery line shows.
          height: AppComponentHeights.buttonMedium,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          ),
          decoration: BoxDecoration(
            color: isConnecting
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                : isConnected
                    ? Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.1)
                    : Theme.of(context)
                        .colorScheme
                        .surface
                        .withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.responsiveBorderRadius(
                  context, AppBorderRadius.button),
            ),
            border: Border.all(
              color: isConnecting
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)
                  : isConnected
                      ? Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.5)
                      : Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child:
              _buildContent(context, isConnecting, connectedDevice, showLabels),
        ),
      ),
    );
  }

  String _semanticsLabel(bool isConnecting, bool isConnected, String? battery) {
    if (isConnecting) return constants.AppStrings.pairButtonSemanticsConnecting;
    if (isConnected) {
      const base = constants.AppStrings.pairButtonSemanticsConnected;
      return battery == null
          ? base
          : '$base, ${constants.AppStrings.pairButtonSemanticsBattery} $battery';
    }
    return constants.AppStrings.pairButtonSemanticsNotConnected;
  }

  /// Always starts with an icon, so the pill is never empty on narrow screens.
  Widget _buildContent(
    BuildContext context,
    bool isConnecting,
    BleDeviceEntity? connectedDevice,
    bool showLabels,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final fontScale = ResponsiveUtils.responsiveFontScale(context);
    final iconSize = ResponsiveUtils.responsiveIconSize(context, 16);
    final gap = SizedBox(
      width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
    );
    final battery =
        connectedDevice?.hasBatteryLevel == true ? connectedDevice : null;

    TextStyle? textStyle(Color color, FontWeight weight) =>
        Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontSize: GridTypography.size12 * fontScale,
              height: GridTypography.height12,
              fontWeight: weight,
            );

    if (isConnecting) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
          ),
          if (showLabels) ...[
            gap,
            Text('Connecting...',
                style: textStyle(colorScheme.primary, FontWeight.normal)),
          ],
        ],
      );
    }

    if (connectedDevice != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: colorScheme.primary, size: iconSize),
          if (showLabels) ...[
            SizedBox(
              width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
            ),
            Text(constants.AppStrings.connected,
                style: textStyle(colorScheme.primary, FontWeight.bold)),
          ],
          if (battery != null) ...[
            gap,
            Icon(
              Icons.battery_std,
              color: colorScheme.primary.withValues(alpha: 0.7),
              size: iconSize,
            ),
            Text(battery.batteryLevelText,
                style: textStyle(colorScheme.primary, FontWeight.normal)),
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.bluetooth,
            color: colorScheme.secondaryContainer, size: iconSize),
        gap,
        Text(
          showLabels
              ? strings.AppStrings.pairDevice
              : constants.AppStrings.pairShort,
          style: textStyle(colorScheme.secondaryContainer, FontWeight.normal),
        ),
      ],
    );
  }
}
