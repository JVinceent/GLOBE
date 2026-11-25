import '../../state/auth_store.dart';

/// One student-facing message per [AuthFailure]. Kept in one place so the
/// Log In and Sign Up forms say the same thing for the same problem.
String authFailureMessage(AuthFailure failure) => switch (failure) {
  AuthFailure.invalidCredentials => 'SR Code or password doesn’t match — or try Sign Up.',
  AuthFailure.duplicateAccount => 'That SR Code already has a profile — try Log In.',
  AuthFailure.invalidSrCode => 'SR Code can only use letters, numbers and dashes.',
  AuthFailure.emailDomainNotAllowed => 'Sign up with your BatStateU school account.',
  AuthFailure.weakPassword => 'Choose a stronger password (at least 8 characters).',
  AuthFailure.emailNotConfirmed => 'Check your school email and tap the confirmation link, then log in.',
  AuthFailure.consentRequired => 'Please agree to the Privacy Notice to create an account.',
  AuthFailure.network => 'Can’t reach the server — check your connection and try again.',
  AuthFailure.canceled => '',
  AuthFailure.unknown => 'Something went wrong — please try again.',
};
