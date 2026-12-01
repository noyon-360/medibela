// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get languageTitle => 'Choose your language';

  @override
  String get languageSubtitle => 'You can change this anytime in Settings.';

  @override
  String get languageSearchHint => 'Search language';

  @override
  String get languageNoResults => 'No language found';

  @override
  String get continueButton => 'Continue';

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameBangla => 'Bangla';

  @override
  String get languageNameArabic => 'Arabic';

  @override
  String get languageNameHindi => 'Hindi';

  @override
  String get languageNameSpanish => 'Spanish';

  @override
  String get languageNameFrench => 'French';

  @override
  String get introSkip => 'Skip';

  @override
  String get introNext => 'Next';

  @override
  String get introGetStarted => 'Get started';

  @override
  String get introRemindersTitle => 'Never miss a dose';

  @override
  String get introRemindersBody =>
      'Gentle reminders for every medicine, with a clear alarm you can trust.';

  @override
  String get introScanTitle => 'Scan the pack, see the medicine';

  @override
  String get introScanBody =>
      'Add medicines with a photo so you always recognise the right one.';

  @override
  String get introFamilyTitle => 'Care that includes family';

  @override
  String get introFamilyBody =>
      'Share with a caregiver so someone is there when you need them.';

  @override
  String introPageLabel(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get introArtReminder => '8:00 AM · Take Paracetamol';

  @override
  String get introArtScanResult => 'Paracetamol 500 mg';

  @override
  String get introArtFamilyDose => 'Amma took her dose';

  @override
  String get introArtYou => 'You';

  @override
  String get introArtCaregiver => 'Caregiver';

  @override
  String get introDisplayTitle => 'Easy to read, your way';

  @override
  String get introDisplayBody =>
      'Bigger text or stronger colours, so every reminder is clear to read.';

  @override
  String get introArtDose => '8:00 AM · 1 tablet';

  @override
  String get introArtMarkTaken => 'Mark as taken';

  @override
  String get introArtModeStandard => 'Standard';

  @override
  String get introArtModeElder => 'Bigger text';

  @override
  String get introArtModeContrast => 'High contrast';

  @override
  String get whoTitle => 'Who will use MediBela?';

  @override
  String get whoSubtitle => 'We tune reminders and text size to fit.';

  @override
  String get whoMyselfTitle => 'For myself';

  @override
  String get whoMyselfBody => 'Track my own medicines and records';

  @override
  String get whoCaregiverTitle => 'For someone I care for';

  @override
  String get whoCaregiverBody => 'Manage a parent, partner or relative';

  @override
  String get whoChildTitle => 'For my child';

  @override
  String get whoChildBody => 'Simple dosing with a parent-controlled view';

  @override
  String get nameTitleMyself => 'What should we call you?';

  @override
  String get nameTitleCaregiver => 'What do you call them?';

  @override
  String get nameTitleChild => 'What\'s your child\'s name?';

  @override
  String get nameSubtitleMyself =>
      'We use it on Home and in reminders, like “Time for your medicine, Sarah”.';

  @override
  String get nameSubtitleCaregiver =>
      'We use it on Home and in reminders, like “Time for Mum\'s medicine”.';

  @override
  String get nameSubtitleChild =>
      'We use it on Home and in reminders, like “Time for Mia\'s medicine”.';

  @override
  String get nameHintMyself => 'Your first name';

  @override
  String get nameHintCaregiver => 'Their name';

  @override
  String get nameHintChild => 'Your child\'s first name';

  @override
  String get nameNote =>
      'You can change this later in Account. It stays on this phone.';

  @override
  String get nameRequired => 'Please enter your name';

  @override
  String get nameInvalid => 'Use letters only';

  @override
  String get permissionsTitle => 'Allow what reminders need';

  @override
  String get permissionsSubtitle =>
      'You stay in control. Change any of these later in Settings.';

  @override
  String get permissionNotificationsTitle => 'Notifications';

  @override
  String get permissionNotificationsBody => 'Alerts when a dose is due';

  @override
  String get permissionExactAlarmsTitle => 'Exact alarms';

  @override
  String get permissionExactAlarmsBody => 'So reminders ring on time';

  @override
  String get permissionCameraTitle => 'Camera';

  @override
  String get permissionCameraBody => 'Scan medicine packs';

  @override
  String get permissionMicrophoneTitle => 'Microphone';

  @override
  String get permissionMicrophoneBody => 'Talk to your assistant';

  @override
  String get permissionsSettingsTitle => 'Change this in Settings';

  @override
  String get permissionsAllowInSettings =>
      'Your phone won\'t ask again. To allow this, open Settings and turn it on for MediBela.';

  @override
  String get permissionsTurnOffInSettings =>
      'To turn this off, open Settings and change it for MediBela.';

  @override
  String get permissionsOpenSettings => 'Open Settings';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get safetyTitle => 'A helper, not a doctor';

  @override
  String get safetyBody =>
      'MediBela reminds you and keeps your records. It does not give medical advice or diagnose. Always follow your doctor or pharmacist.';

  @override
  String get safetyLocalData => 'Your data stays on your phone by default';

  @override
  String get safetyOffline => 'Works without internet';

  @override
  String get safetySharing => 'You choose who can see your records';

  @override
  String get safetyUnderstand => 'I understand';

  @override
  String get assistantTitle => 'Pick your voice assistant';

  @override
  String get assistantSubtitle =>
      'It reads reminders aloud and answers questions about your schedule.';

  @override
  String get assistantAriaName => 'Aria';

  @override
  String get assistantAriaVoice => 'Calm female voice';

  @override
  String get assistantRohanName => 'Rohan';

  @override
  String get assistantRohanVoice => 'Warm male voice';

  @override
  String get assistantPreview => 'Preview';

  @override
  String assistantPreviewLabel(String name) {
    return 'Preview $name\'s voice';
  }

  @override
  String assistantPreviewSample(String name) {
    return 'Hi, I\'m $name. It\'s 8 AM: time for your morning medicine.';
  }

  @override
  String get assistantNoAdvice => 'The assistant never gives medical advice.';

  @override
  String get accountTitle => 'Save your records safely';

  @override
  String get accountSubtitle =>
      'Create an account to back up and share with family, or skip and stay offline.';

  @override
  String get accountIdentifierHint => 'Email or phone number';

  @override
  String get accountPasswordHint => 'Password';

  @override
  String get accountCreate => 'Create account';

  @override
  String get accountOrContinueWith => 'or continue with';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountApple => 'Apple';

  @override
  String get accountSkip => 'Skip, use offline';

  @override
  String get accountIdentifierRequired => 'Enter your email or phone number';

  @override
  String get accountIdentifierInvalid => 'Enter a valid email or phone number';

  @override
  String get accountPasswordRequired => 'Enter a password';

  @override
  String accountPasswordTooShort(int min) {
    return 'Use at least $min characters';
  }

  @override
  String get accountUnavailable =>
      'Accounts aren\'t available yet. You can skip and use MediBela offline.';

  @override
  String get accountFailed => 'Something went wrong. Please try again.';

  @override
  String get navHome => 'Home';

  @override
  String get navMedicines => 'Medicines';

  @override
  String get navStore => 'Store';

  @override
  String get navOrders => 'Orders';

  @override
  String get navAccount => 'Account';
}
