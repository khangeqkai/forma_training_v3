/// Copy for the auth feature screens.
abstract final class AuthStrings {
  static const String enterVerificationCode = 'Enter verification code';
  static const String email = 'Email';
  static const String sendCode = 'Send code';
  static const String tagline = 'Track your training.\nAnywhere, anytime.';
  static const String codeSentTo = 'We\'ve sent a 6 digit code to';
  static String resendCodeIn(Object? value) => 'resend code (${value}s)';
  static const String resendCode = 'Resend code';
  static const String resendNeedsEmail =
      'Go back and enter your email again to get a new code.';
  static const String tapFieldToEnterCode = 'Tap any field to enter your code';
  static const String incorrectCode = 'Incorrect, please try again.';
  static const String didntReceiveCode = 'Didn\'t receive your code?';
  static const String checkSpamFolder =
      'Check your spam folder or try resending.';
}
