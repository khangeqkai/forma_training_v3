/// Application strings for localization and consistency
/// Centralized string constants to avoid hardcoded strings throughout the app
class AppStrings {
  // App information
  static const String appName = 'Forma Training';
  static const String appVersion = '1.0.0';
  
  // Authentication
  static const String signIn = 'Sign In';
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
  static const String deviceSettings = 'Device Settings';
  
  // Profile
  static const String editProfile = 'Edit Profile';
  static const String saveProfile = 'Save Profile';
  static const String profileSaved = 'Profile saved successfully';
  static const String profileSaveError = 'Failed to save profile. Please try again.';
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
  static const String welcome = 'Welcome';
  static const String getStarted = 'Get Started';
  static const String next = 'Next';
  static const String previous = 'Previous';
  static const String finish = 'Finish';
  static const String skip = 'Skip';
  static const String completeOnboarding = 'Complete Onboarding';
  static const String onboardingError = 'Failed to complete onboarding. Please try again.';
  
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
  static const String cancel = 'Cancel';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String confirm = 'Confirm';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String ok = 'OK';
  static const String close = 'Close';
  static const String retry = 'Retry';
  static const String loading = 'Loading...';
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
  static const String disconnectDevice = 'Disconnect Device';
  static const String scanningForDevices = 'Scanning for devices...';
  static const String noDevicesFound = 'No devices found';
  static const String deviceConnectionError = 'Failed to connect to device';
  
  // Errors
  static const String networkError = 'Network error. Please check your connection.';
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
  
  // Private constructor to prevent instantiation
  const AppStrings._();
}