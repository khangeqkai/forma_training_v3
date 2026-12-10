import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../../../core/widgets/glass_panel.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../train_strings.dart';

class DevicePickerModal extends StatefulWidget {
  final TrainingDeviceEntity? initialDevice;
  final List<TrainingDeviceEntity> devices;
  final Function(TrainingDeviceEntity) onDeviceChanged;
  final bool isLoading;

  const DevicePickerModal({
    super.key,
    this.initialDevice,
    required this.devices,
    required this.onDeviceChanged,
    this.isLoading = false,
  });

  @override
  State<DevicePickerModal> createState() => _DevicePickerModalState();
}

class _DevicePickerModalState extends State<DevicePickerModal> {
  late FixedExtentScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    // Set scroll controller to correct initial position
    int initialIndex = 0;
    if (widget.initialDevice != null && widget.devices.isNotEmpty) {
      for (int i = 0; i < widget.devices.length; i++) {
        if (widget.devices[i].id == widget.initialDevice!.id) {
          initialIndex = i;
          break;
        }
      }
    }

    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final bottomPadding = mediaQuery.padding.bottom;
    final topPadding = mediaQuery.padding.top;

    // Calculate modal height dynamically - ensure it doesn't exceed screen bounds
    // Leave space for: top safe area + some margin + bottom safe area + margin
    final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
    final modalHeight = 373.0.clamp(300.0, maxModalHeight);

    return Container(
      height: modalHeight,
      margin: EdgeInsets.only(
        bottom: bottomPadding,
        left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
        right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
      ),
      child: GlassPanel(
        style: GlassPanelStyle.sheet,
        child: Column(
          children: [
            // Header with title
            Container(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxxl),
              padding: EdgeInsets.only(
                top: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                left: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                right: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
              ),
              child: Text(
                TrainStrings.selectYourDevice,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            // Device picker
            Expanded(
              child: widget.isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                    )
                  : widget.devices.isEmpty
                      ? Center(
                          child: Text(
                            TrainStrings.noDevicesAvailable,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: AppOpacity.x60),
                            ),
                          ),
                        )
                      : CupertinoPicker(
                      scrollController: _scrollController,
                      itemExtent: 44,
                      onSelectedItemChanged: (index) {
                        widget.onDeviceChanged(widget.devices[index]);
                      },
                      children: widget.devices.map((device) => 
                        Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: AppSpacing.sm,
                                height: AppSpacing.sm,
                                decoration: BoxDecoration(
                                  color: device.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              AppSizedBox.widthSm,
                              Text(
                                device.displayString,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).toList(),
                    ),
            ),
            // Continue button
            Container(
              height: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xxxl),
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.lg),
                vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
              ),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    // The wheel only reports scrolls, so confirm the item it
                    // shows: opening it and tapping continue picks that one.
                    if (!widget.isLoading && widget.devices.isNotEmpty) {
                      final shown = _scrollController.hasClients
                          ? _scrollController.selectedItem
                          : _scrollController.initialItem;
                      final index = shown.clamp(0, widget.devices.length - 1);
                      widget.onDeviceChanged(widget.devices[index]);
                    }
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                    ),
                  ),
                  child: Text(
                    TrainStrings.continueLowercase,
                    style:
                        Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}