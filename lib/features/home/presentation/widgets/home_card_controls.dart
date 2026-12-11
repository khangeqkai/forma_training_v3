import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/insight_widgets.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../home_strings.dart';

/// Controls shared by the Home cards, so every card puts them in the same
/// place (the trailing slot of an `InsightCard`) and in the same look.

/// Compact device picker: a chip with the chosen device's colour and
/// nickname and a down arrow; tapping opens the list of devices.
class HomeDevicePicker extends StatelessWidget {
  const HomeDevicePicker({
    super.key,
    required this.devices,
    required this.selectedId,
    required this.onChanged,
  });

  final List<TrainingDeviceEntity> devices;
  final String? selectedId;
  final ValueChanged<String> onChanged;

  static const double _maxWidth = 144;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final selected = devices.where((d) => d.id == selectedId).firstOrNull;
    return PopupMenuButton<String>(
      tooltip: HomeStrings.chooseDevice,
      color: AppColors.cardSurface,
      onSelected: onChanged,
      itemBuilder: (context) => [
        for (final device in devices)
          PopupMenuItem<String>(
            value: device.id,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dot(device),
                AppSizedBox.widthSm,
                Flexible(
                  child: Text(device.displayString,
                      overflow: TextOverflow.ellipsis,
                      style: InsightText.body(context)),
                ),
              ],
            ),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal:
                ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
            vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs),
          ),
          decoration: BoxDecoration(
            border:
                Border.all(color: primary.withValues(alpha: AppOpacity.x30)),
            borderRadius: BorderRadius.circular(AppBorderRadius.md),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected != null) ...[_dot(selected), AppSizedBox.widthSm],
              Flexible(
                child: Text(
                  selected?.nickname ?? HomeStrings.chooseDevice,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InsightText.label(context),
                ),
              ),
              Icon(Icons.arrow_drop_down,
                  color: primary,
                  size: ResponsiveUtils.responsiveIconSize(
                      context, AppIconSizes.sm)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(TrainingDeviceEntity device) => Container(
        width: AppSpacing.sm,
        height: AppSpacing.sm,
        decoration: BoxDecoration(color: device.color, shape: BoxShape.circle),
      );
}

/// The gear that opens a card's settings.
class HomeSettingsButton extends StatelessWidget {
  const HomeSettingsButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: HomeStrings.chartSettings,
      visualDensity: VisualDensity.compact,
      icon: Icon(
        Icons.settings,
        color: Theme.of(context).colorScheme.primary,
        size: ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md),
      ),
      onPressed: onPressed,
    );
  }
}

/// Fixed-height area for a card's loading, empty or error state, so a card
/// without a chart still has a calm body and does not jump when data arrives.
class HomeCardPlaceholder extends StatelessWidget {
  const HomeCardPlaceholder({super.key, required this.child});

  final Widget child;

  static const double _height = AppSpacing.xxxl + AppSpacing.xl;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ResponsiveUtils.responsiveSpacing(context, _height),
      child: Center(child: child),
    );
  }
}

/// Spinner for a card that is loading.
class HomeCardSpinner extends StatelessWidget {
  const HomeCardSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    final size = ResponsiveUtils.responsiveIconSize(context, AppIconSizes.md);
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
