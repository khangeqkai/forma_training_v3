/// User-facing copy of the device, BLE testing and calibration screens.
abstract final class DeviceStrings {
  static const deviceNameTooLong =
      'Device name is too long. Use fewer characters.';
  static String severalDevicesForUpdate(int count) =>
      '$count devices are connected. Disconnect all but the one to update, '
      'then start the update again.';
  static String writeFailed(String what, Object error) =>
      "Couldn't write $what to the device: $error";
  static const String readFlag = 'R';
  static const String writeFlag = 'W';
  static const String value = 'Value:';
  static const String enterValueToWrite = 'Enter value to write';
  static const String writeFormatHelper =
      'Format depends on characteristic type';
  static String writeTo(Object? name) => 'Write to $name';
  static const String valueToWrite = 'Value to write';
  static String uuid(Object? uuid) => 'UUID: $uuid';
  static const String write = 'Write';
  static const String uuidCopiedToClipboard = 'UUID copied to clipboard';
  static const String deviceConfigurationControls =
      'Device Configuration Controls';
  static const String adjustableSettings = 'Adjustable Settings';
  static const String readConfigurationFromDevice =
      'Read current configuration from device';
  static const String configureDeviceParameters =
      'Configure device parameters with proper data formatting and validation. Values shown are defaults - use refresh button to read actual device settings.';
  static const String uuidLabel = 'UUID: ';
  static const String notifyFlag = 'N';
  static const String discoveredCharacteristics = 'Discovered Characteristics';
  static const String refresh = 'Refresh';
  static const String allCharacteristicsDiscovered =
      'All characteristics discovered from the connected device';
  static const String noCharacteristicsDiscovered =
      'No characteristics discovered';
  static const String clickRefreshToDiscoverHint =
      'Click Refresh to discover device characteristics';
  static const String serviceUuid = 'Service UUID: ';
  static const String bleTestingInterface = 'BLE Testing Interface';
  static const String bleTestingDescription =
      'Test all BLE characteristics for Forma devices. This interface allows you to read and write individual characteristics for debugging and development.';
  static const String developmentOnly = 'Development Only';
  static String deviceNamed(Object? name) => 'Device: $name';
  static const String initializing = 'Initializing...';
  static const String retryInit = 'Retry Init';
  static const String noDeviceConnected = 'No Device Connected';
  static const String noSensorTitle = 'No sensor connected';
  static const String severalSensorsTitle = 'More than one sensor connected';
  static String severalSensorsMessage(int count) =>
      '$count sensors are connected. Disconnect all but the one to change, '
      'then its settings show here.';
  static const String sensorUnreachableTitle = "Couldn't reach the sensor";
  static const String noSensorMessage =
      'Pair your Forma sensor to change its name, sleep timer and firmware.';
  static const String connectDeviceForBleTesting =
      'Connect to a Forma device in the Production tab to begin BLE testing.';
  static const String ready = 'Ready';
  static const String calibrationInstructions = 'Calibration Instructions';
  static String calibrationRequiresKnownWeight(
          Object? calibrationRecommendedMin,
          Object? calibrationRecommendedMax) =>
      '• Calibration requires a precisely known weight ($calibrationRecommendedMin-${calibrationRecommendedMax}kg recommended)';
  static const String calibrationProcessDuration =
      '• Process takes approximately 25-30 seconds total';
  static String progressOf(Object? progressText) => 'Progress: $progressText';
  static const String calibrationComplete = 'Calibration Complete!';
  static const String calibrationSaved =
      'Calibration data has been saved to device memory and will persist through power cycles.';
  static const String knownWeightKg = 'Known Weight (kg)';
  static const String enterWeightHint = 'Enter weight in kg (e.g., 5.0)';
  static String recommendedWeightRange(Object? calibrationRecommendedMin,
          Object? calibrationRecommendedMax) =>
      'Recommended range: $calibrationRecommendedMin-${calibrationRecommendedMax}kg';
  static const String deviceName = 'Device Name';
  static const String deviceNameHint = 'Forma#MyDevice';
  static const String deviceNameHelper =
      'Must start with Forma# and have at least 1 character after';
  static const String updateName = 'Update Name';
  static const String reset = 'Reset';
  static const String gestureDetectionEnabled = 'Gesture Detection Enabled';
  static String highThreshold(Object? gestureThresholdHigh) =>
      'High Threshold: ${gestureThresholdHigh}M deg/sec';
  static String lowThreshold(Object? gestureThresholdLow) =>
      'Low Threshold: ${gestureThresholdLow}M deg/sec';
  static String minDuration(Object? gestureMinDuration) =>
      'Min Duration: $gestureMinDuration ms';
  static String gestureDebounceTime(Object? gestureDebounceTime) =>
      'Debounce Time: $gestureDebounceTime ms';
  static String timeout(Object? gestureTimeout) =>
      'Timeout: $gestureTimeout ms';
  static const String updateConfig = 'Update Config';
  static const String hallSensorDetectionEnabled =
      'Hall Sensor Detection Enabled';
  static const String leftThresholdRange =
      'Left Threshold (0.1V - 3.9V, step: 0.005V)';
  static const String leftThresholdVolts = 'Left Threshold (V)';
  static const String thresholdRangeResolution =
      'Range: 0.1V - 3.9V (0.005V resolution)';
  static const String rightThresholdRange =
      'Right Threshold (0.1V - 3.9V, step: 0.005V)';
  static const String rightThresholdVolts = 'Right Threshold (V)';
  static String debounceTime(Object? hallDebounceTime) =>
      'Debounce Time: $hallDebounceTime ms';
  static const String triggerDirection = 'Trigger Direction';
  static String sleepTime(Object? sleepTimeMinutes) =>
      'Sleep Time: $sleepTimeMinutes minutes';
  static const String setSleepTime = 'Set Sleep Time';
  static const String firmwareUpdates = 'Firmware Updates';
  static String currentFirmware(Object? currentFirmwareVersion) =>
      'Current: $currentFirmwareVersion';
  static const String loadingFirmwareUpdates = 'Loading firmware updates...';
  static const String firmwareUpToDate = 'Your firmware is up to date';
  static const String noUpdatesAvailable =
      'No updates available for your device.';
  static String version(Object? version) => 'Version $version';
  static const String select = 'Select';
  static const String download = 'Download';
  static const String updateDevice = 'Update Device';
  static String failedToGetConnectedDevices(Object? message) =>
      'Failed to get connected devices: $message';
  static const String noConnectedDeviceFound =
      'No connected device found. Please connect your device first.';
  static const String gestureDetection = 'Gesture Detection';
  static const String hallEffectSensors = 'Hall Effect Sensors';
  static String hallState(Object? currentHallState) =>
      'State: 0x$currentHallState';
  static const String formadue = 'FormaDue';
  static const String connectDeviceForTrainingTest =
      'Connect to a Forma device in the Production tab to test training mode.';
  static const String sleepTimeout = 'Sleep Timeout';
  static const String firmwareVersion = 'Firmware Version';
  static const String readingValue = 'Loading...';
  static const String unableToRead = 'Unable to read';
  static const String retryRead = 'Retry';
  static const String sleepTimeoutUnreadable =
      'Can\'t read the sleep timeout from the device.';
  static const String readingFirmwareVersion =
      'Reading the firmware version of your device...';
  static const String firmwareVersionUnreadable =
      'Can\'t read the current firmware version, so updates can\'t be offered. Reconnect the device and try again.';
  static String enterDeviceName(Object? requiredPrefix) =>
      'Enter device name (must start with $requiredPrefix)';
  static const String editName = 'Edit name';
  static const String gestureSensitivity = 'Gesture Sensitivity';
  static const String sensitivityLevel = 'Sensitivity Level';
  static String applyProfile(Object? name) => 'Apply $name Profile';
  static const String gestureDetectionDisabled =
      'Gesture detection is disabled. Enable it above to configure sensitivity.';
  static const String hallSensorDetection = 'Hall Sensor Detection';
  static const String configureHallThresholds =
      'Configure magnetic sensor thresholds for precise detection.';
  static const String leftThreshold = 'Left Threshold';
  static const String thresholdRange = 'Range: 0.1V - 3.9V';
  static const String rightThreshold = 'Right Threshold';
  static const String applyHallSensorConfig = 'Apply Hall Sensor Config';
  static const String trainingTestMode = 'Training Test Mode';
  static const String trainingTestDescription =
      'Test the training mode functionality with real-time data streaming at 60Hz. '
      'This mode sends weight data, gesture detection, and hall sensor position data. '
      'Updated to 6-byte format: weight (4) + gesture (1) + hall sensor (1).';
  static const String debugModeOnly = 'Debug Mode Only';
  static const String trainingReady = 'Training Ready';
  static String debugConnection(
          Object? isConnected, Object? hasCharacteristics) =>
      'Debug: Connected:$isConnected Chars:$hasCharacteristics';
  static const String trainingControl = 'Training Control';
  static const String dataStream = 'Data Stream';
  static const String sixtyHz = '60Hz';
  static const String optimizedFormat = 'Optimized 3-Byte Format';
  static const String dataStreamContents = 'Weight + Gesture + Hall + Voltage';
  static String bufferPoints(Object? recentDataBuffer) =>
      'Buffer: $recentDataBuffer points • 50% bandwidth savings';
  static String lastData(Object? lastDataReceived) =>
      'Last data: $lastDataReceived';
  static const String sessionStatistics = 'Session Statistics';
  static const String trainingSession = 'Training Session';
  static const String currentValue = 'Current Value';
  static const String hallSensors = 'Hall Sensors';
  static const String formaDueLeftRight = 'FormaDue L↔R';
  static const String forma = 'Forma';
  static const String leftRight = 'L↔R';
}
