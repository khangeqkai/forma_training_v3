import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/device_controller.dart';
import 'device_scanning_widget.dart';
import 'connection_status_widget.dart';
import '../../core/ble_constants.dart';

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
    // Refresh connected devices on widget initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(deviceControllerProvider.notifier).refreshConnectedDevices();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(deviceControllerProvider.notifier).refreshConnectedDevices();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page header
            Text(
              'Forma Device Connection',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Connect to your Forma training devices for real-time workout tracking and data synchronization.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Connection status section
            const ConnectionStatusWidget(),
            
            const SizedBox(height: 16),
            
            // Device scanning section (now includes found devices and connection)
            const DeviceScanningWidget(),
            
            const SizedBox(height: 24),
            
            // Tips and troubleshooting
            _buildTipsSection(context),
            
            // Add some bottom padding for better scrolling experience
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTipsSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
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
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Connection Tips',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          ..._getTips().map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSecondaryContainer,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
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
          
          const SizedBox(height: 8),
          
          // Troubleshooting button
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _showTroubleshootingDialog(context),
              icon: Icon(
                Icons.help_outline,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: Text(
                'Troubleshooting',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
      'Make sure your Forma device is powered on and within ${BleConstants.maxRecommendedDistance}',
      'Ensure Bluetooth is enabled on your phone',
      'Grant location permission when prompted (required for device scanning)',
      'If connection fails, try moving closer to the device (within ${BleConstants.optimalDistance})',
      'Restart Bluetooth if you experience connection issues',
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
            const SizedBox(width: 8),
            const Text('Troubleshooting'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTroubleshootingItem(
                context,
                'Device not found during scan',
                [
                  'Check if device is powered on',
                  'Ensure device is in pairing mode',
                  'Move closer to the device (within ${BleConstants.optimalDistance})',
                  'Restart the scan after a few seconds',
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildTroubleshootingItem(
                context,
                'Connection keeps failing',
                [
                  'Check device battery level',
                  'Clear Bluetooth cache in phone settings',
                  'Restart Bluetooth on your phone',
                  'Try forgetting and reconnecting the device',
                ],
              ),
              
              const SizedBox(height: 16),
              
              _buildTroubleshootingItem(
                context,
                'Permissions issues',
                [
                  'Grant Bluetooth permission in app settings',
                  'Grant location permission (required for scanning)',
                  'Enable "Nearby devices" permission on Android 12+',
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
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
        const SizedBox(height: 8),
        ...solutions.map((solution) => Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 16),
          child: Text(
            '• $solution',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        )),
      ],
    );
  }
}