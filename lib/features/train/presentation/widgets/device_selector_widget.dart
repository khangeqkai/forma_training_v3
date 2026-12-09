import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../core/widgets/glass_panel.dart';
import '../../../../core/widgets/form_field_surface.dart';
import '../train_strings.dart';

class DeviceSelectorWidget extends ConsumerStatefulWidget {
  final String? selectedDeviceId;
  final Function(String? deviceId) onDeviceSelected;
  final bool showSessionCounts;

  const DeviceSelectorWidget({
    super.key,
    this.selectedDeviceId,
    required this.onDeviceSelected,
    this.showSessionCounts = false,
  });

  @override
  ConsumerState<DeviceSelectorWidget> createState() => _DeviceSelectorWidgetState();
}

class _DeviceSelectorWidgetState extends ConsumerState<DeviceSelectorWidget> {
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDevices();
    });
  }

  void _loadDevices() {
    final authState = ref.read(authControllerProvider);
    if (authState.user != null) {
      ref.read(trainingDeviceControllerProvider.notifier)
          .getUserDevices(authState.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deviceState = ref.watch(trainingDeviceControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: EdgeInsets.only(
            bottom: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
          ),
          child: Text(
            TrainStrings.trainingDevice,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Device selector container
        _buildContent(deviceState, colorScheme),

      ],
    );
  }

  Widget _buildContent(TrainingDeviceState deviceState, ColorScheme colorScheme) {
    if (deviceState.isLoading) {
      return const FormFieldSurface(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (deviceState.error != null) {
      return FormFieldSurface(
        fixedHeight: false,
        child: Padding(
          padding: AppEdgeInsets.formField,
          child: Column(
              children: [
                Icon(
                  Icons.error_outline,
                  color: colorScheme.error,
                  size: AppIconSizes.md,
                ),
                AppSizedBox.heightSm,
                Text(
                  TrainStrings.failedToLoadDevices,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
                AppSizedBox.heightSm,
                TextButton(
                  onPressed: _loadDevices,
                  child: const Text(TrainStrings.retry),
                ),
              ],
            ),
        ),
      );
    }

    if (deviceState.devices.isEmpty) {
      return FormFieldSurface(
        fixedHeight: false,
        child: Padding(
          padding: AppEdgeInsets.formField,
          child: Column(
              children: [
                Icon(
                  Icons.devices_other,
                  color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
                  size: AppIconSizes.lg,
                ),
                AppSizedBox.heightSm,
                Text(
                  TrainStrings.noTrainingDevicesFound,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colorScheme.primary.withValues(alpha: AppOpacity.x80),
                  ),
                ),
                AppSizedBox.heightXs,
                Text(
                  TrainStrings.addTrainingDeviceFirst,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
        ),
      );
    }

    // Sort devices: standard device first, then by nickname
    final sortedDevices = List<TrainingDeviceEntity>.from(deviceState.devices);
    sortedDevices.sort((a, b) {
      if (a.id == '00000000-0000-0000-0000-000000000001' && b.id != '00000000-0000-0000-0000-000000000001') return -1;
      if (a.id != '00000000-0000-0000-0000-000000000001' && b.id == '00000000-0000-0000-0000-000000000001') return 1;
      return a.nickname.compareTo(b.nickname);
    });

    // Show device selector like max pull save page - single tappable field
    final selectedDevice = widget.selectedDeviceId != null 
        ? sortedDevices.firstWhere(
            (device) => device.id == widget.selectedDeviceId,
            orElse: () => sortedDevices.first,
          )
        : null;

    return FormFieldSurface(
      onTap: () => _showDevicePicker(context, sortedDevices),
      child: selectedDevice != null
          ? Row(
              children: [
                Container(
                  width: AppSpacing.sm,
                  height: AppSpacing.sm,
                  decoration: BoxDecoration(
                    color: selectedDevice.color,
                    shape: BoxShape.circle,
                  ),
                ),
                AppSizedBox.widthSm,
                Text(
                  '${selectedDevice.nickname} (${selectedDevice.sizeMm.toInt()}mm)',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: colorScheme.primary,
                      ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_drop_down,
                  color: colorScheme.primary.withValues(alpha: AppOpacity.x70),
                  size: AppIconSizes.md,
                ),
              ],
            )
          : Row(
              children: [
                Text(
                  TrainStrings.selectDevice,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: colorScheme.primary.withValues(alpha: AppOpacity.x60),
                      ),
                ),
                const Spacer(),
                Icon(
                  Icons.arrow_drop_down,
                  color: colorScheme.primary.withValues(alpha: AppOpacity.x40),
                  size: AppIconSizes.md,
                ),
              ],
            ),
    );
  }

  void _showDevicePicker(BuildContext context, List<TrainingDeviceEntity> devices) {
    // Find current device index
    int initialIndex = 0;
    if (widget.selectedDeviceId != null) {
      for (int i = 0; i < devices.length; i++) {
        if (devices[i].id == widget.selectedDeviceId) {
          initialIndex = i;
          break;
        }
      }
    }

    // Track the currently selected index in the picker
    int currentSelectedIndex = initialIndex;

    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext modalContext) {
        final colorScheme = Theme.of(modalContext).colorScheme;
        final mediaQuery = MediaQuery.of(modalContext);
        final screenHeight = mediaQuery.size.height;
        final bottomPadding = mediaQuery.padding.bottom;
        final topPadding = mediaQuery.padding.top;

        // Calculate modal height dynamically - ensure it doesn't exceed screen bounds
        final maxModalHeight = screenHeight - topPadding - bottomPadding - 40;
        final modalHeight = 373.0.clamp(300.0, maxModalHeight);

        return Container(
          height: modalHeight,
          margin: EdgeInsets.only(
            bottom: bottomPadding,
            left: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
            right: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
          ),
          child: GlassPanel(
            style: GlassPanelStyle.sheet,
            child: Column(
              children: [
                // Header with title
                Container(
                  height: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.xxxl),
                  padding: EdgeInsets.only(
                    top: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
                    left: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
                    right: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
                  ),
                  child: Text(
                    TrainStrings.selectYourDevice,
                    style: Theme.of(modalContext).textTheme.titleLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                // Device picker
                Expanded(
                  child: CupertinoPicker(
                    scrollController: FixedExtentScrollController(initialItem: initialIndex),
                    itemExtent: 44,
                    onSelectedItemChanged: (index) {
                      // Update the tracked index but don't call the callback yet
                      currentSelectedIndex = index;
                    },
                    children: devices.map((device) => 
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
                              '${device.nickname} (${device.sizeMm.toInt()}mm)',
                              style: Theme.of(modalContext).textTheme.bodyLarge?.copyWith(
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
                  height: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.xxxl),
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
                    vertical: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.sm),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        // Select the currently centered item when continue is pressed
                        widget.onDeviceSelected(devices[currentSelectedIndex].id);
                        Navigator.pop(modalContext);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppBorderRadius.lg),
                        ),
                      ),
                      child: Text(
                        TrainStrings.continueLowercase,
                        style: Theme.of(modalContext).textTheme.titleMedium?.copyWith(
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
      },
    );
  }
}

