import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/ble_constants.dart';
import '../../domain/entities/discovered_characteristic_entity.dart';
import '../controllers/ble_testing_controller.dart';
import '../controllers/device_controller.dart';

class BleTestingWidget extends ConsumerWidget {
  const BleTestingWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch both device connection state and testing controller state
    final deviceState = ref.watch(deviceControllerProvider);
    final testingState = ref.watch(bleTestingControllerProvider);
    final connectedDevices = deviceState.connectedDevices;
    
    // Check if testing controller has an active device connection
    final hasTestingDevice = testingState.connectedDeviceId != null;
    final hasConnectedDevice = connectedDevices.isNotEmpty && hasTestingDevice;
    
    // Debug information (removed for performance)
    
    // Auto-initialize testing controller with first connected device
    ref.listen(deviceControllerProvider, (previous, next) {
      if (next.connectedDevices.isNotEmpty && 
          (previous?.connectedDevices.isEmpty ?? true)) {
        // A device just connected, initialize testing
        final device = next.connectedDevices.first;
        debugPrint('🔄 BleTestingWidget: Auto-initializing with device ${device.name} (${device.id})');
        ref.read(bleTestingControllerProvider.notifier).initializeWithDevice(device.id);
      }
    });
    
    // Also check if we have connected devices but no testing device initialized
    // This handles cases where the testing tab is opened after device connection
    if (connectedDevices.isNotEmpty && !hasTestingDevice) {
      // Schedule initialization for next frame to avoid build-time state changes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (connectedDevices.isNotEmpty && testingState.connectedDeviceId == null) {
          debugPrint('🔄 BleTestingWidget: Late initialization for device ${connectedDevices.first.name} (${connectedDevices.first.id})');
          ref.read(bleTestingControllerProvider.notifier).initializeWithDevice(connectedDevices.first.id);
        }
      });
    }
    
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Connection Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.developer_mode,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'BLE Testing Interface',
                            style: Theme.of(context).textTheme.headlineSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Connection Status Indicator
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: hasConnectedDevice 
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context).colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                hasConnectedDevice ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                                size: 16,
                                color: hasConnectedDevice
                                  ? Theme.of(context).colorScheme.onPrimaryContainer
                                  : Theme.of(context).colorScheme.onErrorContainer,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                hasConnectedDevice ? 'Connected' : 'No Device',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: hasConnectedDevice
                                    ? Theme.of(context).colorScheme.onPrimaryContainer
                                    : Theme.of(context).colorScheme.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Test all BLE characteristics for Forma devices. This interface allows you to read and write individual characteristics for debugging and development.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Development Only',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                        if (hasConnectedDevice) 
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 150),
                              child: Text(
                                'Device: ${connectedDevices.first.name}',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        if (connectedDevices.isNotEmpty && !hasTestingDevice)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.tertiaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Initializing...',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onTertiaryContainer,
                              ),
                            ),
                          ),
                        if (connectedDevices.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              debugPrint('🔧 Manual initialization for device ${connectedDevices.first.id}');
                              ref.read(bleTestingControllerProvider.notifier).checkInitializationStatus();
                              ref.read(bleTestingControllerProvider.notifier).initializeWithDevice(connectedDevices.first.id);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Retry Init',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    
                    // No Device Warning
                    if (connectedDevices.isEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'No Device Connected',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      color: Theme.of(context).colorScheme.error,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Connect to a Forma device in the Production tab to test BLE characteristics.',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onErrorContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Show static characteristics only when no discovery has happened
            if (testingState.discoveredCharacteristics.isEmpty && !testingState.isDiscovering) ...[ 
              // Authentication Service Section (Static - may not exist on device)
              _buildServiceSection(
              context,
              hasConnectedDevice,
              'Authentication Service (Static)',
              'Custom authentication service - these characteristics may not exist on your device',
              BleConstants.customServiceUuid,
              [
                const _CharacteristicInfo(
                  uuid: BleConstants.deviceChallengeUuid,
                  name: 'Device Challenge',
                  description: 'Device sends random challenge to app (Phase 1)',
                  canRead: true,
                  canWrite: false,
                ),
                const _CharacteristicInfo(
                  uuid: BleConstants.appResponseUuid,
                  name: 'App Response',
                  description: 'App sends HMAC response to device challenge (Phase 1)',
                  canRead: false,
                  canWrite: true,
                ),
                const _CharacteristicInfo(
                  uuid: BleConstants.appChallengeUuid,
                  name: 'App Challenge',
                  description: 'App sends random challenge to device (Phase 2)',
                  canRead: false,
                  canWrite: true,
                ),
                const _CharacteristicInfo(
                  uuid: BleConstants.deviceResponseUuid,
                  name: 'Device Response',
                  description: 'Device sends HMAC response to app challenge (Phase 2)',
                  canRead: true,
                  canWrite: false,
                ),
                const _CharacteristicInfo(
                  uuid: BleConstants.authStatusUuid,
                  name: 'Auth Status',
                  description: 'Authentication progress (0=none, 1=app auth, 2=full auth)',
                  canRead: true,
                  canWrite: false,
                ),
              ],
            ),

              const SizedBox(height: 16),

              // Standard BLE Service Section (Static - may not exist on device)
              _buildServiceSection(
                context,
                hasConnectedDevice,
                'Standard BLE Characteristics (Static)',
                'Standard Bluetooth characteristics - these may not exist on your device',
              'Standard BLE Services',
              [
                const _CharacteristicInfo(
                  uuid: BleConstants.batteryLevelUuid,
                  name: 'Battery Level',
                  description: 'Device battery level percentage (0-100%)',
                  canRead: true,
                  canWrite: false,
                ),
                const _CharacteristicInfo(
                  uuid: BleConstants.deviceNameUuid,
                  name: 'Device Name',
                  description: 'BLE device name identifier',
                  canRead: true,
                  canWrite: true,
                ),
              ],
              ),

              const SizedBox(height: 16),

              // Custom Management Service Section (Static - may not exist on device)
              _buildServiceSection(
                context,
                hasConnectedDevice,
                'Custom Management Characteristics (Static)',
                'Device-specific management characteristics - these may not exist on your device',
                'Custom Management Service',
                [
                  const _CharacteristicInfo(
                    uuid: BleConstants.nameChangeUuid,
                    name: 'Name Change',
                    description: 'Change device display name',
                    canRead: true,
                    canWrite: true,
                  ),
                  const _CharacteristicInfo(
                    uuid: BleConstants.sleepTimeUuid,
                    name: 'Sleep Time',
                    description: 'Configure device sleep/idle timeout',
                    canRead: true,
                    canWrite: true,
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            // Dynamically Discovered Characteristics Section
            if (testingState.discoveredCharacteristics.isNotEmpty)
              _buildDiscoveredCharacteristicsSection(context, hasConnectedDevice),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceSection(
    BuildContext context,
    bool hasConnectedDevice,
    String title,
    String description,
    String serviceUuid,
    List<_CharacteristicInfo> characteristics,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Header
            Row(
              children: [
                Icon(
                  Icons.memory,
                  color: Theme.of(context).colorScheme.secondary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (serviceUuid != 'Standard BLE Services' && serviceUuid != 'Custom Management Service') ...[
              const SizedBox(height: 8),
              _buildUuidRow(context, 'Service UUID', serviceUuid),
            ],
            const SizedBox(height: 16),

            // Characteristics
            ...characteristics.map((characteristic) => 
              _buildCharacteristicCard(context, characteristic, hasConnectedDevice)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacteristicCard(BuildContext context, _CharacteristicInfo characteristic, bool hasConnectedDevice) {
    return Consumer(
      builder: (context, ref, child) {
        final testingState = ref.watch(bleTestingControllerProvider);
        final isReading = testingState.readingStates[characteristic.uuid] ?? false;
        final isWriting = testingState.writingStates[characteristic.uuid] ?? false;
        final currentValue = testingState.characteristicValues[characteristic.uuid];
        final operationError = testingState.operationErrors[characteristic.uuid];
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Characteristic Name and Capabilities
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        characteristic.name,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        if (characteristic.canRead)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'R',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        if (characteristic.canRead && characteristic.canWrite)
                          const SizedBox(width: 4),
                        if (characteristic.canWrite)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'W',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  characteristic.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                _buildUuidRow(context, 'UUID', characteristic.uuid),
                const SizedBox(height: 12),

                // Action Buttons and Value Display
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Buttons Row
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (characteristic.canRead)
                          ElevatedButton.icon(
                            onPressed: (!hasConnectedDevice || isReading) ? null : () => _readCharacteristic(context, ref, characteristic),
                            icon: isReading 
                              ? const SizedBox(
                                  width: 16, 
                                  height: 16, 
                                  child: CircularProgressIndicator(strokeWidth: 2)
                                )
                              : const Icon(Icons.download, size: 16),
                            label: Text(isReading ? 'Reading...' : 'Read'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(80, 32),
                            ),
                          ),
                        if (characteristic.canWrite)
                          ElevatedButton.icon(
                            onPressed: (!hasConnectedDevice || isWriting) ? null : () => _showWriteDialog(context, ref, characteristic),
                            icon: isWriting 
                              ? const SizedBox(
                                  width: 16, 
                                  height: 16, 
                                  child: CircularProgressIndicator(strokeWidth: 2)
                                )
                              : const Icon(Icons.upload, size: 16),
                            label: Text(isWriting ? 'Writing...' : 'Write'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(80, 32),
                            ),
                          ),
                      ],
                    ),
                    
                    // Value Display
                    if (currentValue != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Value:',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currentValue,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      Text(
                        'No data available',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
                
                // Error Display
                if (operationError != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 16,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            operationError,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUuidRow(BuildContext context, String label, String uuid) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            uuid,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        IconButton(
          onPressed: () => _copyToClipboard(context, uuid),
          icon: const Icon(Icons.copy, size: 16),
          tooltip: 'Copy UUID',
          constraints: const BoxConstraints(
            minWidth: 32,
            minHeight: 32,
          ),
        ),
      ],
    );
  }

  void _readCharacteristic(BuildContext context, WidgetRef ref, _CharacteristicInfo characteristic) {
    ref.read(bleTestingControllerProvider.notifier)
      .readCharacteristic(characteristic.uuid, characteristic.name);
  }

  void _showWriteDialog(BuildContext context, WidgetRef ref, _CharacteristicInfo characteristic) {
    String inputValue = '';
    final textController = TextEditingController();
    
    // Provide helpful hints based on characteristic type
    String hintText = 'Enter value';
    String helperText = 'Enter as text or hex (e.g., 48656C6C6F for "Hello")';
    
    switch (characteristic.uuid.toUpperCase()) {
      case BleConstants.nameChangeUuid:
        hintText = 'Enter new device name';
        helperText = 'Device name (e.g., "MyFormaDevice")';
        break;
      case BleConstants.sleepTimeUuid:
        hintText = 'Enter sleep time in seconds';
        helperText = 'Sleep timeout in seconds (e.g., 300 for 5 minutes)';
        break;
      default:
        if (characteristic.name.toLowerCase().contains('name')) {
          hintText = 'Enter name';
          helperText = 'Text string or hex bytes';
        }
        break;
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Write to ${characteristic.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                characteristic.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                decoration: InputDecoration(
                  labelText: 'Value to write',
                  hintText: hintText,
                  helperText: helperText,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
                maxLines: null,
                onChanged: (value) {
                  inputValue = value;
                },
              ),
              const SizedBox(height: 8),
              Text(
                'UUID: ${characteristic.uuid}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (inputValue.trim().isNotEmpty) {
                  Navigator.of(dialogContext).pop();
                  ref.read(bleTestingControllerProvider.notifier)
                    .writeCharacteristic(characteristic.uuid, characteristic.name, inputValue.trim());
                }
              },
              child: const Text('Write'),
            ),
          ],
        );
      },
    );
  }


  Widget _buildDiscoveredCharacteristicsSection(BuildContext context, bool hasConnectedDevice) {
    return Consumer(
      builder: (context, ref, child) {
        final testingState = ref.watch(bleTestingControllerProvider);
        final discoveredCharacteristics = testingState.discoveredCharacteristics;
        
        // Group characteristics by service
        final serviceGroups = <String, List<DiscoveredCharacteristicEntity>>{};
        for (final char in discoveredCharacteristics) {
          final serviceName = char.serviceDisplayName;
          serviceGroups.putIfAbsent(serviceName, () => []).add(char);
        }
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(
                      Icons.auto_fix_high,
                      color: Theme.of(context).colorScheme.secondary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Discovered Characteristics',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (testingState.isDiscovering)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: hasConnectedDevice ? () => ref.read(bleTestingControllerProvider.notifier).discoverCharacteristics() : null,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Refresh'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(80, 32),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'All characteristics discovered from the connected device',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                
                if (testingState.discoveryError != null) ...[ 
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 16,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            testingState.discoveryError!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 16),
                
                // Display characteristics grouped by service
                if (serviceGroups.isNotEmpty) ...
                  serviceGroups.entries.map((entry) {
                    final serviceName = entry.key;
                    final characteristics = entry.value;
                    
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Service name header
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            serviceName,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        
                        // Characteristics in this service
                        ...characteristics.map((char) => _buildDiscoveredCharacteristicCard(context, char, hasConnectedDevice)),
                        
                        const SizedBox(height: 12),
                      ],
                    );
                  })
                else ...[ 
                  Text(
                    'No characteristics discovered yet',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDiscoveredCharacteristicCard(BuildContext context, DiscoveredCharacteristicEntity characteristic, bool hasConnectedDevice) {
    return Consumer(
      builder: (context, ref, child) {
        final testingState = ref.watch(bleTestingControllerProvider);
        final isReading = testingState.readingStates[characteristic.uuid] ?? false;
        final isWriting = testingState.writingStates[characteristic.uuid] ?? false;
        final currentValue = testingState.characteristicValues[characteristic.uuid];
        final operationError = testingState.operationErrors[characteristic.uuid];
        
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Characteristic Name and Capabilities
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        characteristic.displayName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        if (characteristic.canRead)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'R',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        if (characteristic.canRead && characteristic.canWrite)
                          const SizedBox(width: 4),
                        if (characteristic.canWrite)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'W',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                        if (characteristic.canNotify)
                          Container(
                            margin: const EdgeInsets.only(left: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.tertiaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'N',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onTertiaryContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  characteristic.displayDescription,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                _buildUuidRow(context, 'UUID', characteristic.uuid),
                const SizedBox(height: 12),

                // Action Buttons and Value Display
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Buttons Row
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (characteristic.canRead)
                          ElevatedButton.icon(
                            onPressed: (!hasConnectedDevice || isReading) ? null : () => _readDiscoveredCharacteristic(context, ref, characteristic),
                            icon: isReading 
                              ? const SizedBox(
                                  width: 16, 
                                  height: 16, 
                                  child: CircularProgressIndicator(strokeWidth: 2)
                                )
                              : const Icon(Icons.download, size: 16),
                            label: Text(isReading ? 'Reading...' : 'Read'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(80, 32),
                            ),
                          ),
                        if (characteristic.canWrite)
                          ElevatedButton.icon(
                            onPressed: (!hasConnectedDevice || isWriting) ? null : () => _showWriteDialogForDiscovered(context, ref, characteristic),
                            icon: isWriting 
                              ? const SizedBox(
                                  width: 16, 
                                  height: 16, 
                                  child: CircularProgressIndicator(strokeWidth: 2)
                                )
                              : const Icon(Icons.upload, size: 16),
                            label: Text(isWriting ? 'Writing...' : 'Write'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(80, 32),
                            ),
                          ),
                      ],
                    ),
                    
                    // Value Display
                    if (currentValue != null) ...[ 
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Value:',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currentValue,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[ 
                      const SizedBox(height: 8),
                      Text(
                        'No data available',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
                
                // Error Display
                if (operationError != null) ...[ 
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 16,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            operationError,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _readDiscoveredCharacteristic(BuildContext context, WidgetRef ref, DiscoveredCharacteristicEntity characteristic) {
    ref.read(bleTestingControllerProvider.notifier)
      .readCharacteristic(characteristic.uuid, characteristic.displayName);
  }

  void _showWriteDialogForDiscovered(BuildContext context, WidgetRef ref, DiscoveredCharacteristicEntity characteristic) {
    String inputValue = '';
    final textController = TextEditingController();
    
    // Provide helpful hints based on characteristic type
    String hintText = 'Enter value';
    String helperText = 'Enter as text or hex (e.g., 48656C6C6F for "Hello")';
    
    if (characteristic.displayName.toLowerCase().contains('name')) {
      hintText = 'Enter device name';
      helperText = 'Device name as text string';
    } else if (characteristic.displayName.toLowerCase().contains('time')) {
      hintText = 'Enter time value';
      helperText = 'Time value in seconds or appropriate format';
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Write to ${characteristic.displayName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                characteristic.displayDescription,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: textController,
                decoration: InputDecoration(
                  labelText: 'Value to write',
                  hintText: hintText,
                  helperText: helperText,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
                maxLines: null,
                onChanged: (value) {
                  inputValue = value;
                },
              ),
              const SizedBox(height: 8),
              Text(
                'UUID: ${characteristic.uuid}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (inputValue.trim().isNotEmpty) {
                  Navigator.of(dialogContext).pop();
                  ref.read(bleTestingControllerProvider.notifier)
                    .writeCharacteristic(characteristic.uuid, characteristic.displayName, inputValue.trim());
                }
              },
              child: const Text('Write'),
            ),
          ],
        );
      },
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('UUID copied to clipboard'),
        duration: Duration(seconds: 1),
      ),
    );
  }
}

class _CharacteristicInfo {
  final String uuid;
  final String name;
  final String description;
  final bool canRead;
  final bool canWrite;

  const _CharacteristicInfo({
    required this.uuid,
    required this.name,
    required this.description,
    required this.canRead,
    required this.canWrite,
  });
}