import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/border_radius.dart';
import '../../../../core/theme/icon_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/services/logger_service.dart';
import '../controllers/device_controller.dart';
import 'device_scanning_widget.dart';
import 'connection_status_widget.dart';

class DeviceConnectionWidget extends ConsumerStatefulWidget {
  const DeviceConnectionWidget({super.key});

  @override
  ConsumerState<DeviceConnectionWidget> createState() => _DeviceConnectionWidgetState();
}

class _DeviceConnectionWidgetState extends ConsumerState<DeviceConnectionWidget> 
    with AutomaticKeepAliveClientMixin {
  
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    LoggerService.info('DeviceConnectionWidget: initState called');
    // Refresh connected devices on widget initialization with timeout handling
    WidgetsBinding.instance.addPostFrameCallback((_) {
      LoggerService.info('DeviceConnectionWidget: Post-frame callback executing');
      ref.read(deviceControllerProvider.notifier).refreshConnectedDevicesWithTimeout();
    });
  }

  @override
  void dispose() {
    LoggerService.info('DeviceConnectionWidget: dispose called');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    LoggerService.debug('DeviceConnectionWidget: build called');
    
    return RefreshIndicator(
      onRefresh: () async {
        LoggerService.info('DeviceConnectionWidget: Pull-to-refresh triggered');
        await ref.read(deviceControllerProvider.notifier).refreshConnectedDevices();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppEdgeInsets.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page header
            Text(
              AppStrings.formaDevice,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            AppSizedBox.heightSm,
            
            Text(
              AppStrings.deviceConnectionDescription,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            
            AppSizedBox.heightLg,
            
            // Connection status section
            const ConnectionStatusWidget(),
            
            AppSizedBox.heightMd,
            
            // Device scanning section (now includes found devices and connection)
            const DeviceScanningWidget(),
            
            AppSizedBox.heightLg,
            
            // Tips and troubleshooting
            _buildTipsSection(context),
            
            // Add some bottom padding for better scrolling experience
            AppSizedBox.heightXl,
          ],
        ),
      ),
    );
  }

  Widget _buildTipsSection(BuildContext context) {
    return Container(
      padding: AppEdgeInsets.md,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: AppBorderRadii.large,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: Theme.of(context).colorScheme.onSecondaryContainer,
                size: AppIconSizes.medium,
              ),
              AppSizedBox.widthSm,
              Text(
                AppStrings.connectionTips,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          AppSizedBox.heightSm,
          
          ..._getTips().map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(top: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                    borderRadius: BorderRadius.circular(AppBorderRadius.small / 3),
                  ),
                ),
                AppSizedBox.widthSm,
                Expanded(
                  child: Text(
                    tip,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          )),
          
          AppSizedBox.heightSm,
          
          // Troubleshooting button
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _showTroubleshootingDialog(context),
              icon: Icon(
                Icons.help_outline,
                size: AppIconSizes.small,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: Text(
                AppStrings.troubleshooting,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _getTips() {
    return [
      AppStrings.deviceTip1,
      AppStrings.deviceTip2,
      AppStrings.deviceTip3,
      AppStrings.deviceTip4,
      AppStrings.deviceTip5,
    ];
  }

  void _showTroubleshootingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.help_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            AppSizedBox.widthSm,
            const Text(AppStrings.troubleshooting),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTroubleshootingItem(
                context,
                AppStrings.deviceNotFoundTitle,
                [
                  AppStrings.deviceNotFoundTip1,
                  AppStrings.deviceNotFoundTip2,
                  AppStrings.deviceNotFoundTip3,
                  AppStrings.deviceNotFoundTip4,
                ],
              ),
              
              AppSizedBox.heightMd,
              
              _buildTroubleshootingItem(
                context,
                AppStrings.connectionFailingTitle,
                [
                  AppStrings.connectionFailingTip1,
                  AppStrings.connectionFailingTip2,
                  AppStrings.connectionFailingTip3,
                  AppStrings.connectionFailingTip4,
                ],
              ),
              
              AppSizedBox.heightMd,
              
              _buildTroubleshootingItem(
                context,
                AppStrings.permissionsIssuesTitle,
                [
                  AppStrings.permissionsIssuesTip1,
                  AppStrings.permissionsIssuesTip2,
                  AppStrings.permissionsIssuesTip3,
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  Widget _buildTroubleshootingItem(BuildContext context, String title, List<String> solutions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        AppSizedBox.heightSm,
        ...solutions.map((solution) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs, left: AppSpacing.md),
          child: Text(
            '• $solution',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        )),
      ],
    );
  }
}