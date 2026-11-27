// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get findYourPerfectPlace => 'உங்கள் சிறந்த இடத்தைக் கண்டறியுங்கள்';

  @override
  String get getStartedDescription =>
      'சொத்துக்களைக் கண்டறியுங்கள், நம்பகமான முகவர்களுடன் இணையுங்கள், உங்கள் இல்லமாக அழைக்கக்கூடிய இடத்தைக் கண்டறியுங்கள்.';

  @override
  String get getStarted => 'தொடங்குங்கள்';

  @override
  String get alreadyHaveAccountSignIn => 'ஏற்கனவே கணக்கு உள்ளதா? உள்நுழையவும்';

  @override
  String get selectLanguage => 'மொழி';

  @override
  String get createYourAccount => 'உங்கள் கணக்கை உருவாக்கவும்';

  @override
  String get createAccountSubtitle =>
      'உங்கள் சிறந்த இடத்தைக் கண்டறிய கணக்கை உருவாக்கவும்.';

  @override
  String get firstName => 'முதல் பெயர்';

  @override
  String get lastName => 'கடைசிப் பெயர்';

  @override
  String get requiredField => 'தேவை';

  @override
  String get email => 'மின்னஞ்சல்';

  @override
  String get enterYourEmail => 'உங்கள் மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get emailRequired => 'மின்னஞ்சல் தேவை';

  @override
  String get enterValidEmail => 'சரியான மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get phoneNumber => 'தொலைபேசி எண்';

  @override
  String get enterYourPhoneNumber => 'உங்கள் தொலைபேசி எண்ணை உள்ளிடவும்';

  @override
  String get password => 'கடவுச்சொல்';

  @override
  String get createPassword => 'கடவுச்சொல்லை உருவாக்கவும்';

  @override
  String get passwordRequired => 'கடவுச்சொல் தேவை';

  @override
  String get passwordMinLength =>
      'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்';

  @override
  String get confirmPassword => 'கடவுச்சொல்லை உறுதிப்படுத்தவும்';

  @override
  String get confirmYourPassword => 'உங்கள் கடவுச்சொல்லை உறுதிப்படுத்தவும்';

  @override
  String get passwordsDoNotMatch => 'கடவுச்சொற்கள் பொருந்தவில்லை';

  @override
  String get buyerAgreement => 'வாங்குபவர் ஒப்பந்தம்';

  @override
  String get acceptBuyerAgreementError =>
      'கணக்கை உருவாக்குவதற்கு முன் வாங்குபவர் ஒப்பந்தத்தைப் படித்து ஏற்கவும்.';

  @override
  String get accountCreatedSuccess => 'கணக்கு வெற்றிகரமாக உருவாக்கப்பட்டது.';

  @override
  String get registrationFailed => 'பதிவு தோல்வியடைந்தது.';

  @override
  String get createAccount => 'கணக்கை உருவாக்கவும்';

  @override
  String get loginFailed =>
      'உள்நுழைவு தோல்வியடைந்தது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get googleLoginFailed =>
      'Google உள்நுழைவு தோல்வியடைந்தது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get resetPassword => 'கடவுச்சொல்லை மீட்டமைக்கவும்';

  @override
  String get resetPasswordDescription =>
      'உங்கள் பதிவுசெய்யப்பட்ட மின்னஞ்சல் முகவரியை உள்ளிடவும், உங்கள் கணக்கை மீட்டெடுக்க உதவுவோம்.';

  @override
  String passwordRecoverySent(String email) {
    return 'கடவுச்சொல் மீட்டெடுப்பு வழிமுறைகள் $email க்கு அனுப்பப்பட்டன.';
  }

  @override
  String get sendResetInstructions => 'மீட்டமைப்பு வழிமுறைகளை அனுப்பவும்';

  @override
  String get backTooltip => 'பின்செல்';

  @override
  String get configureServerIp => 'சர்வர் IP ஐ உள்ளமைக்கவும்';

  @override
  String get welcomeBack => 'மீண்டும் வருக';

  @override
  String get signInSubtitle =>
      'உங்கள் சொத்துக்கள் மற்றும் செயல்பாடுகளை அணுக உள்நுழையவும்';

  @override
  String get emailAddress => 'மின்னஞ்சல் முகவரி';

  @override
  String get pleaseEnterEmail => 'உங்கள் மின்னஞ்சலை உள்ளிடவும்';

  @override
  String get pleaseEnterValidEmail => 'சரியான மின்னஞ்சல் முகவரியை உள்ளிடவும்';

  @override
  String get enterYourPassword => 'உங்கள் கடவுச்சொல்லை உள்ளிடவும்';

  @override
  String get pleaseEnterPassword => 'உங்கள் கடவுச்சொல்லை உள்ளிடவும்';

  @override
  String get forgotPassword => 'கடவுச்சொல்லை மறந்துவிட்டீர்களா?';

  @override
  String get signIn => 'உள்நுழையவும்';

  @override
  String get orContinueWith => 'அல்லது இதன் மூலம் தொடரவும்';

  @override
  String get continueWithGoogle => 'Google மூலம் தொடரவும்';

  @override
  String get dontHaveAccount => 'கணக்கு இல்லையா?';

  @override
  String get userAccountProfile => 'பயனர் கணக்கு & சுயவிவரம்';

  @override
  String get chooseLanguage => 'மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get notifications => 'அறிவிப்புகள்';

  @override
  String get notificationsSubtitle =>
      'பார்வைகள் & சலுகைகள் குறித்த உடனடி அறிவிப்புகள்';

  @override
  String get privacySecurity => 'தனியுரிமை & பாதுகாப்பு';

  @override
  String get privacySecuritySubtitle =>
      'பங்கு அடிப்படையிலான சரிபார்க்கப்பட்ட அணுகல்';

  @override
  String get serverEnvironment => 'சர்வர் சூழல்';

  @override
  String get helpSupport => 'உதவி & ஆதரவு';

  @override
  String get helpSupportSubtitle => 'ZoGo உதவியாளரைத் தொடர்பு கொள்ளவும்';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String get signOutSubtitle =>
      'இந்த சாதனத்திலிருந்து அமர்வைப் பாதுகாப்பாக அழிக்கவும்';

  @override
  String get logOutTitle => 'வெளியேறு';

  @override
  String get logOutConfirm =>
      'ZoGo Realtor இலிருந்து வெளியேற விரும்புகிறீர்களா?';

  @override
  String get cancel => 'ரத்து செய்';
}
