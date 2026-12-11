/// Copy for the training devices feature.
abstract final class TrainingDevicesStrings {
  // Device form fields
  static const String nicknameHint = 'nickname';
  static const String selectSize = 'Select size';
  static const String done = 'Done';

  // Create device dialog
  static const String createNewDevice = 'Create New Device';
  static const String deviceName = 'Device Name';
  static const String enterDeviceName = 'Enter device name';
  static const String color = 'Color';
  static const String tapToChooseColor = 'Tap to choose color';
  static const String chooseColor = 'Choose Color';
  static const String create = 'Create';
  static const String deviceNameEmpty = 'Device name cannot be empty';
  static const String userNotAuthenticated = 'User not authenticated';
  static const String deviceCreated = 'Device created successfully';
  static const String createFailed = 'Failed to create device';

  static String sizeLabel(int mm) => 'Size: ${mm}mm';
  static String createFailedWith(Object error) =>
      'Failed to create device: $error';

  // Device list item
  static const String deleteDeviceWarning =
      'Are you sure you want to delete this device?\n\n'
      'This action cannot be undone.';
  static const String deviceDeleted = 'Device deleted successfully';
  static const String deleteFailed = 'Failed to delete device';

  static String sizeMm(int mm) => '$mm mm';

  // Device list page
  static const String deviceTagsTitle = 'Edges and boards';
  static const String noDevicesYet = 'No devices yet';
  static const String addFirstDevice =
      'Add your first training device to get started';
  static const String errorLoadingDevices = 'Error loading devices';
  static const String signInRequired = 'Sign In Required';
  static const String signInToManageDevices =
      'Please sign in to manage your devices';

  static String customDevicesLoadFailed(Object error) =>
      "Couldn't load your custom devices: $error";
  static String deleteDeviceNamed(String name) => 'Delete $name';
}
