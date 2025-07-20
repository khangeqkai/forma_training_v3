import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../device/presentation/controllers/device_controller.dart';
import '../../../device/domain/entities/ble_device_entity.dart';
import '../../../home/presentation/widgets/device_pairing_dialog.dart';
import '../../../train/presentation/pages/training_session_page.dart';

class AddPage extends ConsumerWidget {
  const AddPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'page_accessed',
      feature: 'add',
      context: {
        'page_type': 'training_selection',
        'user_intent': 'training_start',
        'feature_status': 'active',
      },
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveUtils.responsiveSpacing(context, 17.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 17)),
                
                // Header section
                Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back/Add icon
                      Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                        ),
                        child: Icon(
                          Icons.add,
                          color: Theme.of(context).colorScheme.primary,
                          size: 24,
                        ),
                      ),
                      // Small spacing between icon and title
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.smMd)),
                      // Time to train title - give it more space
                      Expanded(
                        child: Text(
                          'Time to train.',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 20 * ResponsiveUtils.responsiveFontScale(context),
                            height: 1.0,
                          ),
                        ),
                      ),
                      
                      SizedBox(width: ResponsiveUtils.responsiveSpacing(context, 12)),
                      // Pair Device button
                      _buildPairDeviceButton(context, ref),
                    ],
                ),
                
                SizedBox(height: ResponsiveUtils.responsiveSpacing(context, 40)),
                
                // Training cards section
                Expanded(
                  child: Column(
                    children: [
                      
                      // Playground card
                      _buildTrainingCard(
                        context: context,
                        title: 'Playground',
                        description: 'Have a muck around.',
                        icon: Icons.accessibility_new,
                        onTap: () => _handleTrainingSelection(context, ref, 'playground'),
                      ),
                      
                      const SizedBox(height: AppSpacing.md),
                      
                      // Max pull card
                      _buildTrainingCard(
                        context: context,
                        title: 'Max pull',
                        description: 'Test your peak pull force.',
                        icon: Icons.timeline,
                        onTap: () => _handleTrainingSelection(context, ref, 'max_pull'),
                      ),
                      
                      const SizedBox(height: AppSpacing.md),
                      
                      // Protocols card
                      _buildTrainingCard(
                        context: context,
                        title: 'Protocols',
                        description: '3 ways to improve finger density.',
                        icon: Icons.repeat,
                        onTap: () => _handleTrainingSelection(context, ref, 'protocols'),
                      ),
                      
                      const Spacer(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }

  Widget _buildTrainingCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: ResponsiveUtils.isSmallMobile(context) ? 95 : 103,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 17.5, sigmaY: 17.5),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 20)),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 0.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveBorderRadius(context, 20)),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveUtils.isMobile(context) ? AppSpacing.lg : AppSpacing.xl,
                    vertical: ResponsiveUtils.isMobile(context) ? AppSpacing.md : AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      // Icon
                      SizedBox(
                        width: ResponsiveUtils.isSmallMobile(context) ? 28 : 32,
                        height: ResponsiveUtils.isSmallMobile(context) ? 28 : 32,
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: ResponsiveUtils.isSmallMobile(context) ? 20 : 24,
                        ),
                      ),
                      
                      SizedBox(width: ResponsiveUtils.isMobile(context) ? AppSpacing.md : AppSpacing.lg),
                      
                      // Text content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              title,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: ResponsiveUtils.isSmallMobile(context) ? 22 : 25,
                                color: Colors.white,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              description,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.normal,
                                fontSize: ResponsiveUtils.isSmallMobile(context) ? 11 : 12,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Info icon
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: Icon(
                          Icons.info_outline,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPairDeviceButton(BuildContext context, WidgetRef ref) {
    final isSmallScreen = ResponsiveUtils.isSmallMobile(context);
    final deviceState = ref.watch(deviceControllerProvider);
    final isConnected = deviceState.connectedDevices.isNotEmpty;
    final connectedDevice = isConnected ? deviceState.connectedDevices.first : null;
    
    // Determine button text and battery display
    String buttonText = 'Pair Device';
    
    return GestureDetector(
      onTap: () {
        if (!isConnected) {
          showDialog(
            context: context,
            builder: (BuildContext context) => const DevicePairingDialog(),
          );
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveUtils.responsiveSpacing(context, AppSpacing.md),
          vertical: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm),
        ),
        decoration: BoxDecoration(
          color: isConnected 
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
              : Theme.of(context).colorScheme.surface.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(
            ResponsiveUtils.responsiveBorderRadius(context, 35),
          ),
          border: Border.all(
            color: isConnected 
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)
                : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isConnected) ...[
              Icon(
                Icons.bluetooth,
                color: Theme.of(context).colorScheme.secondaryContainer, // Orange
                size: ResponsiveUtils.responsiveIconSize(context, 16),
              ),
              SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.sm)),
            ],
            if (!isSmallScreen || ResponsiveUtils.isTablet(context))
              isConnected 
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                            size: ResponsiveUtils.responsiveIconSize(context, 16),
                          ),
                          SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                          Text(
                            'Connected',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (connectedDevice?.hasBatteryLevel == true)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.battery_std,
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.7),
                              size: ResponsiveUtils.responsiveIconSize(context, 14),
                            ),
                            SizedBox(width: ResponsiveUtils.responsiveSpacing(context, AppSpacing.xs)),
                            Text(
                              connectedDevice!.batteryLevelText,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 11 * ResponsiveUtils.responsiveFontScale(context),
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                    ],
                  )
                : Text(
                    buttonText,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.secondaryContainer, // Orange
                      fontSize: 12 * ResponsiveUtils.responsiveFontScale(context),
                      fontWeight: FontWeight.normal,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  void _handleTrainingSelection(BuildContext context, WidgetRef ref, String trainingType) {
    final deviceState = ref.read(deviceControllerProvider);
    final isConnected = deviceState.connectedDevices.isNotEmpty;

    LoggerService.logUserAction(
      action: 'training_selected',
      feature: 'add',
      context: {
        'training_type': trainingType,
        'selection_method': 'card_tap',
        'device_connected': isConnected,
      },
    );

    if (!isConnected) {
      // Show device pairing dialog if not connected
      LoggerService.logUserAction(
        action: 'device_pairing_required',
        feature: 'add',
        context: {
          'training_type': trainingType,
          'trigger': 'training_selection',
        },
      );
      
      showDialog(
        context: context,
        builder: (BuildContext context) => const DevicePairingDialog(),
      );
    } else {
      // Navigate to training session if connected
      LoggerService.logUserAction(
        action: 'training_session_navigation',
        feature: 'add',
        context: {
          'training_type': trainingType,
          'device_connected': true,
        },
      );
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TrainingSessionPage(trainingType: trainingType),
        ),
      );
    }
  }
} 