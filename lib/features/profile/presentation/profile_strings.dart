/// Copy for the profile feature screens.
abstract final class ProfileStrings {
  static const String helpSupport = 'Help & Support';
  static const String emergencyDisclaimer =
      'For training-related injuries or emergencies, please contact your healthcare provider or emergency services immediately.';
  static const String errorLoadingProfile = 'Error loading profile';
  static const String profileLoadFailed =
      "Couldn't load your profile. Please try again.";
  static const String profileCheckFailed =
      "Couldn't check your profile. Please try again.";
  static const String profileMissing =
      "Your profile couldn't be found. Try again, or sign out and back in.";
  static const String signInRequired = 'Sign In Required';
  static const String pleaseSignInToAccess =
      'Please sign in to access your profile';
  static const String deleteAccount = 'Delete account';
  static const String deleteAccountFailed =
      "Your account couldn't be deleted. Check your connection and try again.";
  static const String deleteAccountPhotoFailed =
      "Your photo couldn't be removed, so your account was not deleted. Check your connection and try again.";
  static const String deleteAccountSignInAgain =
      'Your sign-in has expired, so your account was not deleted. Sign out, sign back in and try again.';
  static const String deleteAccountSignOutFailed =
      'Your account was deleted, but this device could not be cleared. Please restart the app.';
  static const String thisActionCannotBeReversed =
      'This action cannot be reversed. All your data will be permanently deleted including:\n\n• Profile information\n• Training sessions\n• Device settings\n• All personal data';
  static const String typeDeleteMeToConfirm = 'Type "delete me" to confirm:';
  static const String deleteMe = 'delete me';
  static const String yesDeleteForever = 'Yes, Delete Forever';
  static const String noClimbingGradesAvailable =
      'No climbing grades available';
  static const String noScalesAvailable = 'No scales available';
  static String failedToLoadClimbingGrades(Object? value) =>
      'Failed to load climbing grades: $value';
  static const String boulderingGrade = 'Bouldering Grade';
  static const String selectYourHighestBoulderingGrade =
      'Select your highest bouldering grade';
  static const String sportClimbingGrade = 'Sport Climbing Grade';
  static const String selectYourHighestSportClimbing =
      'Select your highest sport climbing grade';
  static const String pleaseSelectAtLeastOne =
      'Please select at least one climbing grade to continue';
  static const String fullName = 'Full name';
  static const String username = 'Username';
  static const String birthdate = 'Birthdate';
  static const String gender = 'Gender';
  static const String enterYourFullName = 'Enter your full name';
  static const String continueButton = 'Continue';
  static const String done = 'Done';
  static const String tellUsAboutYourself = 'Tell us about yourself!';
  static String boulderGrade(Object? value) => 'Boulder: $value';
  static String leadGrade(Object? value) => 'Lead: $value';
  static const String photoPickFailed =
      'Could not open the camera or photos. Check that this app is allowed '
      'to use them, then try again.';
  static const String clearGrade = 'Clear';
  static const String gradeNotSet = 'Not set';
  static const String gradeLoading = 'Loading';
  static const String gradeLoadFailed = 'Could not load';
  static const String areYouSureYouWant = 'Are you sure you want to sign out?';
  static const String profilePicture = 'Profile Picture';
  static const String chooseHowYouDLike =
      'Choose how you\'d like to update your profile picture.';
  static const String takePhoto = 'Take Photo';
  static const String chooseFromGallery = 'Choose from Gallery';
  static const String removePhoto = 'Remove Photo';
  static String selectClimbingLevel(Object? value) => 'Select $value level';
  static const String selectScaleFirst = 'Select scale first';
  static const String selectYourBirthdate = 'Select your birthdate';
  static const String selectHeightWeight = 'Select height & weight';
  static const String unsyncedChangesTitle = 'Not uploaded yet';
  static String unsyncedChangesMessage(int count) =>
      '$count ${count == 1 ? 'change has' : 'changes have'} not uploaded '
      'yet. Signing out deletes ${count == 1 ? 'it' : 'them'} from this '
      'device. Go online and wait for the upload, or sign out anyway.';
  static const String signOutAnyway = 'Sign out anyway';
  static const String signingOut = 'Signing out...';
  static String signOutFailed(Object? value) => 'Failed to sign out: $value';
  static String unsyncedCheckFailed(Object? value) =>
      'Could not check for changes waiting to upload, so you are still '
      'signed in: $value';
  static const String editProfile = 'Edit profile';
  static const String heightAndWeight = 'Height and weight';
  static const String bouldering = 'Bouldering';
  static const String sportClimbing = 'Sport climbing';
  static String couldNotSaveProfile(String reason) =>
      "Couldn't save your profile: $reason";
  static const String profileNotLoaded =
      "Your profile hasn't loaded yet. Go back and try again.";
  static const String trainingGroup = 'Training';
  static const String preferencesGroup = 'Preferences';
  static const String accountGroup = 'Account';
  static const String yourNumbersMenu = 'Your numbers';
  static String yourNumbersSubtitle(String duration) => '$duration under load';
  static const String edgesAndBoardsMenu = 'Edges and boards';
  static const String formaSensorMenu = 'Forma sensor';
  static const String sensorConnected = 'Connected';
  static const String sensorNotConnected = 'Not connected';
  static const String unitsMenu = 'Units';
  static String couldNotChangeUnits(Object? reason) =>
      "Couldn't change units: $reason";
  static const String signOutMenu = 'Sign out';
  static const String deleteAccountMenu = 'Delete account';
  static const String setHeightAndWeight = 'Set height and weight';
}
