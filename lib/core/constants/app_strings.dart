/// Application-wide string constants
/// Provides consistent text content throughout the application
class AppStrings {
  // Authentication strings
  static const String signIn = 'Sign In';
  static const String verifyCode = 'Verify Code';
  static const String welcome = 'Welcome';
  static const String email = 'Email';
  static const String enterEmailAddress = 'Enter your email address';
  static const String pleaseEnterEmail = 'Please enter your email';
  static const String pleaseEnterValidEmail =
      'Please enter a valid email address';
  static const String sendCode = 'Send Code';
  static const String verify = 'Verify';
  static const String resendCode = 'Resend Code';
  static const String clear = 'Clear';
  static const String changeEmail = 'Change Email';
  static const String dismiss = 'Dismiss';

  // Authentication descriptions
  static const String enterEmailToGetStarted =
      'Enter your email address to get started';
  static const String weSentYouCode = 'We sent you a 6-digit code';
  static const String youAreNowSignedIn = 'You are now signed in';
  static const String enterCodeSentTo = 'Enter the code sent to';
  static const String authenticationSuccessful = 'Authentication successful!';

  // OTP related strings
  static const String resendIn = 'Resend in';
  static const String seconds = 's';

  // Error handling strings
  static const String somethingWentWrong = 'Something went wrong';
  static const String pleaseCheckConnection =
      'Please check your internet connection and try again';
  static const String requestTimedOut = 'Request timed out. Please try again';
  static const String operationCancelled = 'Operation was cancelled';

  // Loading states
  static const String loading = 'Loading...';
  static const String processing = 'Processing...';
  static const String verifying = 'Verifying...';
  static const String sending = 'Sending...';
  static const String disconnecting = 'Disconnecting...';

  // Accessibility strings
  static const String otpFieldAccessibility = 'OTP digit input field';
  static const String backButtonAccessibility = 'Go back';
  static const String sendCodeButtonAccessibility = 'Send verification code';
  static const String verifyButtonAccessibility = 'Verify OTP code';
  static const String resendButtonAccessibility = 'Resend verification code';
  static const String clearButtonAccessibility = 'Clear OTP input';

  // Validation messages
  static const String emailRequired = 'Email address is required';
  static const String validEmailRequired = 'Please enter a valid email address';
  static const String otpRequired = 'Verification code is required';
  static const String otpIncomplete = 'Please enter the complete 6-digit code';

  // Success messages
  static const String otpSentSuccessfully =
      'Verification code sent successfully';
  static const String otpVerifiedSuccessfully = 'Code verified successfully';
  static const String signInSuccessful = 'Sign in successful';

  // Device connection strings
  static const String formaDevice = 'Forma Device Connection';
  static const String deviceConnectionDescription =
      'Connect to your Forma training devices for real-time workout tracking and data synchronization.';
  static const String connectionTips = 'Connection Tips';
  static const String troubleshooting = 'Troubleshooting';
  static const String setupRequired = 'Setup Required';
  static const String noDevicesConnected = 'No devices connected';
  static const String scanForDevices =
      'Scan for devices to connect to your Forma device';
  static const String scanForDevicesButton = 'Scan for Devices';
  static const String stopScanning = 'Stop Scanning';
  static const String connectToDevice = 'Connect to Device';
  static const String disconnect = 'Disconnect';
  static const String disconnectDevice = 'Disconnect Device';
  static const String cancel = 'Cancel';
  static const String close = 'Close';
  static const String connect = 'Connect';
  static const String connecting = 'Connecting...';
  static const String connected = 'Connected';
  static const String connectionStatus = 'Connection Status';
  static const String formaDeviceScanner = 'Forma Device Scanner';
  static const String formaDeviceFound = 'Forma Device Found!';
  static const String readyToScan = 'Ready to scan';
  static const String scanningForDevices = 'Scanning for Forma devices...';
  static const String scanFailed = 'Scan failed';
  static const String deviceFoundSingle = 'Forma device found';
  static const String devicesFoundMultiple = 'Forma devices found';
  static const String signal = 'Signal';
  static const String connectToThisDevice = 'Connect to this Forma device?';
  static const String areYouSureDisconnect =
      'Are you sure you want to disconnect from';
  static const String otherDevicesFound = 'other device found nearby';
  static const String otherDevicesFoundMultiple = 'other devices found nearby';
  static const String lastConnectionAttempt = 'Last connection attempt';
  static const String justNow = 'Just now';
  static const String attempt = 'Attempt';

  // Device error messages
  static const String bluetoothMustBeEnabled = 'Bluetooth must be enabled';
  static const String bluetoothPermissionRequired =
      'Bluetooth permission required';
  static const String locationPermissionRequired =
      'Location permission required';

  // Device tips
  static const String deviceTip1 =
      'Make sure your Forma device is powered on and within 5 meters';
  static const String deviceTip2 = 'Ensure Bluetooth is enabled on your phone';
  static const String deviceTip3 =
      'Grant location permission when prompted (required for device scanning)';
  static const String deviceTip4 =
      'If connection fails, try moving closer to the device (within 2 meters)';
  static const String deviceTip5 =
      'Restart Bluetooth if you experience connection issues';

  // Troubleshooting sections
  static const String deviceNotFoundTitle = 'Device not found during scan';
  static const String deviceNotFoundTip1 = 'Check if device is powered on';
  static const String deviceNotFoundTip2 = 'Ensure device is in pairing mode';
  static const String deviceNotFoundTip3 =
      'Move closer to the device (within 2 meters)';
  static const String deviceNotFoundTip4 =
      'Restart the scan after a few seconds';

  static const String connectionFailingTitle = 'Connection keeps failing';
  static const String connectionFailingTip1 = 'Check device battery level';
  static const String connectionFailingTip2 =
      'Clear Bluetooth cache in phone settings';
  static const String connectionFailingTip3 = 'Restart Bluetooth on your phone';
  static const String connectionFailingTip4 =
      'Try forgetting and reconnecting the device';

  static const String permissionsIssuesTitle = 'Permissions issues';
  static const String permissionsIssuesTip1 =
      'Grant Bluetooth permission in app settings';
  static const String permissionsIssuesTip2 =
      'Grant location permission (required for scanning)';
  static const String permissionsIssuesTip3 =
      'Enable "Nearby devices" permission on Android 12+';

  // Pairing: nothing found
  static const String noFormaDeviceTitle = 'No Forma device found';
  static const String noFormaDeviceIntro = 'Check these, then scan again:';
  static const String noFormaDeviceCheckPower =
      'Turn the device on. Its light should blink.';
  static const String noFormaDeviceCheckDistance =
      'Keep it within 3 m of your phone.';
  static const String noFormaDeviceCheckOtherPhone =
      'Disconnect it from any other phone.';
  static const String scanAgain = 'Scan again';
  static const String connectionHelp = 'Still stuck? Connection help';

  // Pairing: permission explainer (Android / iOS only)
  static const String permissionExplainerTitle =
      'Forma uses Bluetooth to find your device';
  static const String permissionExplainerBodyIos =
      'Next, your phone asks for Bluetooth access. We never read where you are.';
  static const String permissionExplainerBodyAndroid =
      'Next, your phone asks for Bluetooth access. Android also asks for Location because Bluetooth scans need it. We never read where you are.';
  static const String notNow = 'Not now';
  static const String continueLabel = 'Continue';

  // Pairing: missing permission errors
  static const String openSettings = 'Open settings';
  static const String bluetoothTurnedOff =
      'Bluetooth is turned off. Turn it on, then scan again.';
  static const String bluetoothPermissionMissingAndroid =
      'Nearby devices (Bluetooth) permission is off. Allow it in Settings to find your device.';
  static const String bluetoothPermissionMissingIos =
      'Bluetooth access is off for Forma. Allow it in Settings to find your device.';
  static const String locationPermissionMissing =
      'Location permission is off. Bluetooth scans need it, and Forma never reads where you are. Allow it in Settings.';

  // Pair button
  static const String pairShort = 'Pair';
  static const String pairButtonSemanticsConnected = 'Device connected';
  static const String pairButtonSemanticsBattery = 'battery';
  static const String pairButtonSemanticsConnecting = 'Connecting to device';
  static const String pairButtonSemanticsNotConnected =
      'No device connected. Tap to pair.';

  // Private constructor to prevent instantiation
  const AppStrings._();
}
