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
  static const String scanForDevicesButton = 'Scan for devices';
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

  // App information
  static const String appName = 'Forma Training';
  static const String appVersion = '1.0.0';

  // Authentication
  static const String signOut = 'Sign Out';
  static const String signUp = 'Sign Up';
  static const String signInWithGoogle = 'Sign in with Google';
  static const String signInError = 'Sign in failed. Please try again.';
  static const String signOutError = 'Sign out failed. Please try again.';

  // Navigation
  static const String home = 'Home';
  static const String history = 'History';
  static const String train = 'Train';
  static const String schedule = 'Schedule';
  static const String social = 'Social';
  static const String profile = 'Profile';
  static const String settings = 'Settings';
  static const String deviceSettings = 'Device settings';

  // Profile
  static const String editProfile = 'Edit Profile';
  static const String saveProfile = 'Save Profile';
  static const String profileSaved = 'Profile saved successfully';
  static const String profileSaveError =
      'Failed to save profile. Please try again.';
  static const String name = 'Name';
  static const String dateOfBirth = 'Date of Birth';
  static const String gender = 'Gender';
  static const String weight = 'Weight';
  static const String height = 'Height';
  static const String male = 'Male';
  static const String female = 'Female';
  static const String other = 'Other';
  static const String preferNotToSay = 'Prefer not to say';

  // Onboarding
  static const String getStarted = 'Get Started';
  static const String next = 'Next';
  static const String previous = 'Previous';
  static const String finish = 'Finish';
  static const String skip = 'Skip';
  static const String completeOnboarding = 'Complete Onboarding';
  static const String onboardingError =
      'Failed to complete onboarding. Please try again.';

  // Units
  static const String metric = 'Metric';
  static const String imperial = 'Imperial';
  static const String unitSystem = 'Unit System';
  static const String kg = 'kg';
  static const String lbs = 'lbs';
  static const String cm = 'cm';
  static const String ftIn = 'ft/in';
  static const String feet = 'ft';
  static const String inches = 'in';

  // Form validation
  static const String nameRequired = 'Name is required';
  static const String nameMinLength = 'Name must be at least 2 characters';
  static const String nameMaxLength = 'Name must be less than 50 characters';
  static const String dateOfBirthRequired = 'Date of birth is required';
  static const String weightRequired = 'Weight is required';
  static const String heightRequired = 'Height is required';
  static const String weightInvalid = 'Please enter a valid weight';
  static const String heightInvalid = 'Please enter a valid height';
  static const String ageMinimum = 'You must be at least 13 years old';
  static const String ageMaximum = 'Age cannot exceed 120 years';

  // Weight validation messages
  static const String weightTooLow = 'Weight must be at least 20 kg (44 lbs)';
  static const String weightTooHigh = 'Weight cannot exceed 300 kg (661 lbs)';

  // Height validation messages
  static const String heightTooLow = 'Height must be at least 100 cm (3\'3")';
  static const String heightTooHigh = 'Height cannot exceed 250 cm (8\'2")';

  // General UI
  static const String save = 'Save';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String confirm = 'Confirm';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String ok = 'OK';
  static const String retry = 'Retry';
  static const String error = 'Error';
  static const String success = 'Success';

  // Theme
  static const String lightMode = 'Light Mode';
  static const String darkMode = 'Dark Mode';
  static const String systemMode = 'System Mode';
  static const String theme = 'Theme';

  // Device
  static const String device = 'Device';
  static const String deviceConnected = 'Device Connected';
  static const String deviceDisconnected = 'Device Disconnected';
  static const String connectDevice = 'Connect Device';
  static const String noDevicesFound = 'No devices found';
  static const String deviceConnectionError = 'Failed to connect to device';

  // Errors
  static const String networkError =
      'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError = 'An unknown error occurred.';
  static const String tryAgain = 'Please try again.';

  // Empty states
  static const String noDataAvailable = 'No data available';
  static const String noWorkoutsFound = 'No workouts found';
  static const String noHistoryFound = 'No history found';

  // Tooltips and hints
  static const String enterYourName = 'Enter your name';
  static const String selectDateOfBirth = 'Select your date of birth';
  static const String selectGender = 'Select your gender';
  static const String enterWeight = 'Enter your weight';
  static const String enterHeight = 'Enter your height';
  static const String enterFeet = 'Feet';
  static const String enterInches = 'Inches';

  // Climbing grades
  static const String selectType = 'Select type';
  static const String selectScale = 'Select scale';
  static const String failedToLoadGrades = 'Failed to load climbing grades';

  // Training related strings
  static const String playground = 'Playground';
  static const String maxPull = 'Max Pull';
  static const String protocols = 'Protocols';

  // Navigation sections
  static const String benchmarks = 'Benchmarks';

  // Benchmark types
  static const String acceleration = 'Acceleration';
  static const String powerLock = 'Power Lock';

  // Training types
  static const String power = 'Power';

  // Training descriptions
  static const String playgroundDescription = 'Have a muck around.';
  static const String maxPullDescription = 'Test your peak pull force.';
  static const String protocolsDescription =
      '3 ways to improve finger density.';

  // Benchmark descriptions
  static const String accelerationDescription = 'Test explosive power.';
  static const String powerLockDescription = 'Measure grip strength endurance.';

  // Training descriptions
  static const String powerDescription = 'Build explosive strength.';

  // Status messages
  static const String comingSoon = 'Coming Soon';

  // Bodyweight load failure
  static const String bodyweightLoadFailedTitle =
      "Couldn't load your bodyweight";
  static const String bodyweightLoadFailedMessage =
      'Your profile is needed to record this session accurately. '
      'Check your connection and try again.';

  // Upload
  /// [what]: one of the uploadData names below, e.g. "max pull tests".
  static String uploadDiscarded(String what) =>
      "Changes to your $what couldn't be saved to your account and were "
      'dropped.';
  static const String uploadDataProfile = 'profile';
  static const String uploadDataClimbingDetails = 'height, weight and grades';
  static const String uploadDataDevices = 'devices';
  static const String uploadDataWorkouts = 'workouts';
  static const String uploadDataMaxPullTests = 'max pull tests';
  static const String uploadDataWorkoutSessions = 'workout sessions';

  // Startup and sync start
  static const String startupFailedTitle = "Couldn't start the app";
  static const String startupFailedMessage =
      'The app could not open its local storage or reach its services. '
      'Check that this browser allows site storage (private windows often '
      "don't) and that you are online, then try again.";
  static const String syncStartFailed =
      'Your data could not start syncing.';

  // Device pairing
  static const String pairDevice = 'Pair device';

  // First download on a new device
  static const String downloadingSessions = 'Downloading your sessions';
  static const String downloadingSessionsDetail =
      'They appear here as soon as they arrive.';

  const AppStrings._();
}
