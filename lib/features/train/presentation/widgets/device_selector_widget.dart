import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gradient_borders/gradient_borders.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../training_devices/domain/entities/training_device_entity.dart';
import '../../../training_devices/presentation/controllers/training_device_controller.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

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
            'Training Device',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 18 * ResponsiveUtils.responsiveFontScale(context),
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
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (deviceState.error != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              color: colorScheme.error,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              'Failed to load devices',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loadDevices,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (deviceState.devices.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              Icons.devices_other,
              color: colorScheme.primary.withValues(alpha: 0.6),
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              'No training devices found',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.primary.withValues(alpha: 0.8),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add a training device first to enable device-specific targets',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary.withValues(alpha: 0.6),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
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

    return GestureDetector(
      onTap: () => _showDevicePicker(context, sortedDevices),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: selectedDevice != null
            ? Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: selectedDevice.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${selectedDevice.nickname} (${selectedDevice.sizeMm.toInt()}mm)',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.primary,
                          fontSize: 16,
                        ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_drop_down,
                    color: colorScheme.primary.withValues(alpha: 0.7),
                    size: 24,
                  ),
                ],
              )
            : Row(
                children: [
                  Text(
                    'Select device',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.primary.withValues(alpha: 0.6),
                          fontSize: 16,
                        ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_drop_down,
                    color: colorScheme.primary.withValues(alpha: 0.4),
                    size: 24,
                  ),
                ],
              ),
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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colorScheme.surface.withValues(alpha: 0.5),
                      colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  border: GradientBoxBorder(
                    gradient: LinearGradient(
                      colors: [
                        colorScheme.primary,
                        colorScheme.secondaryContainer,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    // Header with title
                    Container(
                      height: ResponsiveUtils.responsiveSpacing(modalContext, 60),
                      padding: EdgeInsets.only(
                        top: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
                        left: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
                        right: ResponsiveUtils.responsiveSpacing(modalContext, AppSpacing.lg),
                      ),
                      child: Text(
                        'Select your device',
                        style: Theme.of(modalContext).textTheme.titleLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: (Theme.of(modalContext).textTheme.titleLarge?.fontSize ?? 20) *
                              ResponsiveUtils.responsiveFontScale(modalContext),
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
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: device.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${device.nickname} (${device.sizeMm.toInt()}mm)',
                                  style: TextStyle(
                                    color: colorScheme.onSurface,
                                    fontSize: 16,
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
                      height: ResponsiveUtils.responsiveSpacing(modalContext, 60),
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
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            'continue',
                            style: Theme.of(modalContext).textTheme.titleMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                              fontSize: (Theme.of(modalContext).textTheme.titleMedium?.fontSize ?? 15) *
                                  ResponsiveUtils.responsiveFontScale(modalContext),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

