/// What happened after a generated file was handed to the platform.
enum FileExportOutcome {
  /// The user picked a target in the share sheet (app, Files, Drive...).
  shared,

  /// The user closed the share sheet without picking a target.
  dismissed,

  /// The share sheet opened, but the platform does not report what the user
  /// did with it (Android before API 22).
  handedOff,

  /// The browser saved the file to the downloads folder.
  downloaded,
}
