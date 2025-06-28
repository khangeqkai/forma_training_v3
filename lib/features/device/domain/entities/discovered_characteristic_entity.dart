import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/ble_constants.dart';

part 'discovered_characteristic_entity.freezed.dart';

@freezed
class DiscoveredCharacteristicEntity with _$DiscoveredCharacteristicEntity {
  const factory DiscoveredCharacteristicEntity({
    required String uuid,
    required String serviceUuid,
    required List<CharacteristicProperty> properties,
    String? descriptiveText,
    String? serviceName,
    String? characteristicName,
  }) = _DiscoveredCharacteristicEntity;
}

@freezed
class CharacteristicProperty with _$CharacteristicProperty {
  const factory CharacteristicProperty.read() = _Read;
  const factory CharacteristicProperty.write() = _Write;
  const factory CharacteristicProperty.notify() = _Notify;
  const factory CharacteristicProperty.indicate() = _Indicate;
  const factory CharacteristicProperty.writeWithoutResponse() = _WriteWithoutResponse;
  const factory CharacteristicProperty.broadcast() = _Broadcast;
  const factory CharacteristicProperty.extendedProperties() = _ExtendedProperties;
}

extension DiscoveredCharacteristicEntityX on DiscoveredCharacteristicEntity {
  bool get canRead => properties.any((p) => p is _Read);
  bool get canWrite => properties.any((p) => p is _Write || p is _WriteWithoutResponse);
  bool get canNotify => properties.any((p) => p is _Notify);
  bool get canIndicate => properties.any((p) => p is _Indicate);
  
  String get displayName {
    if (characteristicName != null) return characteristicName!;
    
    // Known standard GATT UUIDs
    switch (uuid.toUpperCase()) {
      // Battery Service (0x180F)
      case BleConstants.batteryLevelUuid:
        return 'Battery Level';
      
      // Generic Access Profile (0x1800)
      case BleConstants.deviceNameUuid:
        return 'Device Name';
      case '2A01':
        return 'Appearance';
      case '2A02':
        return 'Peripheral Privacy Flag';
      case '2A03':
        return 'Reconnection Address';
      case '2A04':
        return 'Peripheral Preferred Connection Parameters';
      
      // Generic Attribute Profile (0x1801)
      case '2A05':
        return 'Service Changed';
      
      // Device Information Service (0x180A)
      case BleConstants.systemIdUuid:
        return 'System ID';
      case BleConstants.modelNumberUuid:
        return 'Model Number String';
      case BleConstants.serialNumberUuid:
        return 'Serial Number String';
      case BleConstants.firmwareRevisionUuid:
        return 'Firmware Revision String';
      case BleConstants.hardwareRevisionUuid:
        return 'Hardware Revision String';
      case BleConstants.softwareRevisionUuid:
        return 'Software Revision String';
      case BleConstants.manufacturerNameUuid:
        return 'Manufacturer Name String';
      case '2A2A':
        return 'IEEE 11073-20601 Regulatory Certification Data List';
      case BleConstants.pnpIdUuid:
        return 'PnP ID';
      
      // Heart Rate Service (0x180D)
      case '2A37':
        return 'Heart Rate Measurement';
      case '2A38':
        return 'Body Sensor Location';
      case '2A39':
        return 'Heart Rate Control Point';
      
      // Current Time Service (0x1805)
      case '2A2B':
        return 'Current Time';
      case '2A0F':
        return 'Local Time Information';
      case '2A14':
        return 'Reference Time Information';
      
      // Environmental Sensing Service (0x181A)
      case '2A6E':
        return 'Temperature';
      case '2A6F':
        return 'Humidity';
      case '2A76':
        return 'UV Index';
      
      // Nordic UART Service
      case '6E400002-B5A3-F393-E0A9-E50E24DCCA9E':
        return 'Nordic UART TX';
      case '6E400003-B5A3-F393-E0A9-E50E24DCCA9E':
        return 'Nordic UART RX';
      
      // Forma Authentication Service Characteristics
      case BleConstants.deviceChallengeUuid:
        return 'Device Challenge';
      case BleConstants.appResponseUuid:
        return 'App Response';
      case BleConstants.appChallengeUuid:
        return 'App Challenge';
      case BleConstants.deviceResponseUuid:
        return 'Device Response';
      case BleConstants.authStatusUuid:
        return 'Authentication Status';
      
      // Forma Custom Management Characteristics
      case BleConstants.nameChangeUuid:
        return 'Name Change';
      case BleConstants.sleepTimeUuid:
        return 'Sleep Time';
      
      default:
        return 'Unknown Characteristic';
    }
  }
  
  String get displayDescription {
    if (descriptiveText != null) return descriptiveText!;
    
    // Known standard GATT UUIDs descriptions
    switch (uuid.toUpperCase()) {
      // Battery Service (0x180F)
      case BleConstants.batteryLevelUuid:
        return 'Device battery level percentage (0-100%)';
      
      // Generic Access Profile (0x1800)
      case BleConstants.deviceNameUuid:
        return 'BLE device name identifier';
      case '2A01':
        return 'External appearance of device';
      case '2A02':
        return 'Privacy flag for this peripheral';
      case '2A03':
        return 'Device reconnection address';
      case '2A04':
        return 'Preferred connection parameters';
      
      // Generic Attribute Profile (0x1801)
      case '2A05':
        return 'Indication when services have changed';
      
      // Device Information Service (0x180A)
      case BleConstants.systemIdUuid:
        return 'Structure containing unique device identifiers';
      case BleConstants.modelNumberUuid:
        return 'Model number assigned by the device vendor';
      case BleConstants.serialNumberUuid:
        return 'Serial number for a particular instance of the device';
      case BleConstants.firmwareRevisionUuid:
        return 'Firmware revision string (e.g., "1.0.0")';
      case BleConstants.hardwareRevisionUuid:
        return 'Hardware revision string (e.g., "1.0.0")';
      case BleConstants.softwareRevisionUuid:
        return 'Software revision string for the software within the device';
      case BleConstants.manufacturerNameUuid:
        return 'Manufacturer name string (e.g., "Forma Training Pty Ltd Australia")';
      case '2A2A':
        return 'IEEE 11073-20601 regulatory certification data';
      case BleConstants.pnpIdUuid:
        return 'Plug and Play ID information';
      
      // Heart Rate Service (0x180D)
      case '2A37':
        return 'Heart rate measurement value';
      case '2A38':
        return 'Body location of heart rate sensor';
      case '2A39':
        return 'Control point for heart rate service';
      
      // Current Time Service (0x1805)
      case '2A2B':
        return 'Current time with date and timezone';
      case '2A0F':
        return 'Local time zone and DST information';
      case '2A14':
        return 'Reference time information';
      
      // Environmental Sensing Service (0x181A)
      case '2A6E':
        return 'Temperature measurement in Celsius';
      case '2A6F':
        return 'Humidity percentage measurement';
      case '2A76':
        return 'UV index measurement';
      
      // Nordic UART Service
      case '6E400002-B5A3-F393-E0A9-E50E24DCCA9E':
        return 'Nordic UART transmit characteristic';
      case '6E400003-B5A3-F393-E0A9-E50E24DCCA9E':
        return 'Nordic UART receive characteristic';
      
      // Forma Authentication Service Characteristics
      case BleConstants.deviceChallengeUuid:
        return 'Device sends random challenge to app (Phase 1 of authentication)';
      case BleConstants.appResponseUuid:
        return 'App sends HMAC response to device challenge (Phase 1)';
      case BleConstants.appChallengeUuid:
        return 'App sends random challenge to device (Phase 2 of authentication)';
      case BleConstants.deviceResponseUuid:
        return 'Device sends HMAC response to app challenge (Phase 2)';
      case BleConstants.authStatusUuid:
        return 'Authentication progress (0=none, 1=app authenticated, 2=fully authenticated)';
      
      // Forma Custom Management Characteristics
      case BleConstants.nameChangeUuid:
        return 'Change device display name';
      case BleConstants.sleepTimeUuid:
        return 'Configure device sleep/idle timeout in seconds';
      
      default:
        return 'Custom characteristic - properties: ${_propertiesToString()}';
    }
  }
  
  String _propertiesToString() {
    final propStrings = <String>[];
    if (canRead) propStrings.add('Read');
    if (canWrite) propStrings.add('Write');
    if (canNotify) propStrings.add('Notify');
    if (canIndicate) propStrings.add('Indicate');
    return propStrings.join(', ');
  }
  
  String get serviceDisplayName {
    if (serviceName != null) return serviceName!;
    
    // Known standard GATT service UUIDs
    switch (serviceUuid.toUpperCase()) {
      // Standard 16-bit UUIDs (these can appear as short or full UUID format)
      case '1800':
      case '00001800-0000-1000-8000-00805F9B34FB':
        return 'Generic Access Profile';
      case '1801':
      case '00001801-0000-1000-8000-00805F9B34FB':
        return 'Generic Attribute Profile';
      case '1802':
      case '00001802-0000-1000-8000-00805F9B34FB':
        return 'Immediate Alert';
      case '1803':
      case '00001803-0000-1000-8000-00805F9B34FB':
        return 'Link Loss';
      case '1804':
      case '00001804-0000-1000-8000-00805F9B34FB':
        return 'Tx Power';
      case '1805':
      case '00001805-0000-1000-8000-00805F9B34FB':
        return 'Current Time Service';
      case '1806':
      case '00001806-0000-1000-8000-00805F9B34FB':
        return 'Reference Time Update Service';
      case '1807':
      case '00001807-0000-1000-8000-00805F9B34FB':
        return 'Next DST Change Service';
      case '1808':
      case '00001808-0000-1000-8000-00805F9B34FB':
        return 'Glucose';
      case '1809':
      case '00001809-0000-1000-8000-00805F9B34FB':
        return 'Health Thermometer';
      case '180A':
      case '0000180A-0000-1000-8000-00805F9B34FB':
        return 'Device Information Service';
      case '180D':
      case '0000180D-0000-1000-8000-00805F9B34FB':
        return 'Heart Rate Service';
      case '180E':
      case '0000180E-0000-1000-8000-00805F9B34FB':
        return 'Phone Alert Status Service';
      case '180F':
      case '0000180F-0000-1000-8000-00805F9B34FB':
        return 'Battery Service';
      case '1810':
      case '00001810-0000-1000-8000-00805F9B34FB':
        return 'Blood Pressure';
      case '1811':
      case '00001811-0000-1000-8000-00805F9B34FB':
        return 'Alert Notification Service';
      case '1812':
      case '00001812-0000-1000-8000-00805F9B34FB':
        return 'Human Interface Device';
      case '1813':
      case '00001813-0000-1000-8000-00805F9B34FB':
        return 'Scan Parameters';
      case '1814':
      case '00001814-0000-1000-8000-00805F9B34FB':
        return 'Running Speed and Cadence';
      case '1815':
      case '00001815-0000-1000-8000-00805F9B34FB':
        return 'Automation IO';
      case '1816':
      case '00001816-0000-1000-8000-00805F9B34FB':
        return 'Cycling Speed and Cadence';
      case '1818':
      case '00001818-0000-1000-8000-00805F9B34FB':
        return 'Cycling Power';
      case '1819':
      case '00001819-0000-1000-8000-00805F9B34FB':
        return 'Location and Navigation';
      case '181A':
      case '0000181A-0000-1000-8000-00805F9B34FB':
        return 'Environmental Sensing';
      case '181B':
      case '0000181B-0000-1000-8000-00805F9B34FB':
        return 'Body Composition';
      case '181C':
      case '0000181C-0000-1000-8000-00805F9B34FB':
        return 'User Data';
      case '181D':
      case '0000181D-0000-1000-8000-00805F9B34FB':
        return 'Weight Scale';
      case '181E':
      case '0000181E-0000-1000-8000-00805F9B34FB':
        return 'Bond Management';
      case '181F':
      case '0000181F-0000-1000-8000-00805F9B34FB':
        return 'Continuous Glucose Monitoring';
      case '1820':
      case '00001820-0000-1000-8000-00805F9B34FB':
        return 'Internet Protocol Support';
      case '1821':
      case '00001821-0000-1000-8000-00805F9B34FB':
        return 'Indoor Positioning';
      case '1822':
      case '00001822-0000-1000-8000-00805F9B34FB':
        return 'Pulse Oximeter';
      case '1823':
      case '00001823-0000-1000-8000-00805F9B34FB':
        return 'HTTP Proxy';
      case '1824':
      case '00001824-0000-1000-8000-00805F9B34FB':
        return 'Transport Discovery';
      case '1825':
      case '00001825-0000-1000-8000-00805F9B34FB':
        return 'Object Transfer';
      case '1826':
      case '00001826-0000-1000-8000-00805F9B34FB':
        return 'Fitness Machine';
      case '1827':
      case '00001827-0000-1000-8000-00805F9B34FB':
        return 'Mesh Provisioning';
      case '1828':
      case '00001828-0000-1000-8000-00805F9B34FB':
        return 'Mesh Proxy';
      
      // Nordic UART Service
      case '6E400001-B5A3-F393-E0A9-E50E24DCCA9E':
        return 'Nordic UART Service';
      
      // Forma custom services
      case BleConstants.customServiceUuid:
        return 'Forma Authentication Service';
      
      default:
        return 'Custom Service';
    }
  }
}