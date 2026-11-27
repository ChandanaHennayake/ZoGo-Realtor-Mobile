// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get findYourPerfectPlace => 'Find your perfect place';

  @override
  String get getStartedDescription =>
      'Discover properties, connect with trusted agents, and find a place you can call home.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get alreadyHaveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get selectLanguage => 'Language';

  @override
  String get createYourAccount => 'Create your account';

  @override
  String get createAccountSubtitle =>
      'Create an account to find your perfect place.';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get requiredField => 'Required';

  @override
  String get email => 'Email';

  @override
  String get enterYourEmail => 'Enter your email';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get enterValidEmail => 'Enter a valid email';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get enterYourPhoneNumber => 'Enter your phone number';

  @override
  String get password => 'Password';

  @override
  String get createPassword => 'Create a password';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get confirmYourPassword => 'Confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get buyerAgreement => 'Buyer Agreement';

  @override
  String get acceptBuyerAgreementError =>
      'Please read and accept the Buyer Agreement before creating an account.';

  @override
  String get accountCreatedSuccess => 'Account created successfully.';

  @override
  String get registrationFailed => 'Registration failed.';

  @override
  String get createAccount => 'Create Account';

  @override
  String get loginFailed => 'Login failed. Please try again.';

  @override
  String get googleLoginFailed => 'Google login failed. Please try again.';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordDescription =>
      'Enter your registered email address and we will assist you in recovering your account.';

  @override
  String passwordRecoverySent(String email) {
    return 'Password recovery instructions sent to $email.';
  }

  @override
  String get sendResetInstructions => 'Send Reset Instructions';

  @override
  String get backTooltip => 'Back';

  @override
  String get configureServerIp => 'Configure Server IP';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInSubtitle => 'Sign in to access your properties & activities';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email address';

  @override
  String get enterYourPassword => 'Enter your password';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get signIn => 'Sign In';

  @override
  String get orContinueWith => 'OR CONTINUE WITH';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get userAccountProfile => 'User Account & Profile';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsSubtitle => 'Instant alerts on visits & offers';

  @override
  String get privacySecurity => 'Privacy & Security';

  @override
  String get privacySecuritySubtitle => 'Role-based verified access';

  @override
  String get serverEnvironment => 'Server Environment';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get helpSupportSubtitle => 'Contact ZoGo concierge';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutSubtitle => 'Securely clear session from this device';

  @override
  String get logOutTitle => 'Log Out';

  @override
  String get logOutConfirm =>
      'Are you sure you want to sign out from ZoGo Realtor?';

  @override
  String get cancel => 'Cancel';
}
