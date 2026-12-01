import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
  ];

  /// Language screen (onboarding) title.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageTitle;

  /// Language screen subtitle under the title.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get languageSubtitle;

  /// Placeholder of the search box on the Language screen.
  ///
  /// In en, this message translates to:
  /// **'Search language'**
  String get languageSearchHint;

  /// Shown on the Language screen when the search matches nothing.
  ///
  /// In en, this message translates to:
  /// **'No language found'**
  String get languageNoResults;

  /// Main button that moves to the next onboarding step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Name of the English language, written in the current app language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEnglish;

  /// Name of the Bangla (Bengali) language, written in the current app language.
  ///
  /// In en, this message translates to:
  /// **'Bangla'**
  String get languageNameBangla;

  /// Name of the Arabic language, written in the current app language.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageNameArabic;

  /// Name of the Hindi language, written in the current app language.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get languageNameHindi;

  /// Name of the Spanish language, written in the current app language.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageNameSpanish;

  /// Name of the French language, written in the current app language.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageNameFrench;

  /// Intro (onboarding): link at the top that skips the intro pages.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get introSkip;

  /// Intro: main button on pages 1 and 2.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get introNext;

  /// Intro: main button on the last page.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get introGetStarted;

  /// Intro page 1 title.
  ///
  /// In en, this message translates to:
  /// **'Never miss a dose'**
  String get introRemindersTitle;

  /// Intro page 1 text.
  ///
  /// In en, this message translates to:
  /// **'Gentle reminders for every medicine, with a clear alarm you can trust.'**
  String get introRemindersBody;

  /// Intro page 2 title.
  ///
  /// In en, this message translates to:
  /// **'Scan the pack, see the medicine'**
  String get introScanTitle;

  /// Intro page 2 text.
  ///
  /// In en, this message translates to:
  /// **'Add medicines with a photo so you always recognise the right one.'**
  String get introScanBody;

  /// Intro page 3 title.
  ///
  /// In en, this message translates to:
  /// **'Care that includes family'**
  String get introFamilyTitle;

  /// Intro page 3 text.
  ///
  /// In en, this message translates to:
  /// **'Share with a caregiver so someone is there when you need them.'**
  String get introFamilyBody;

  /// Intro: screen-reader label of the page dots.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String introPageLabel(int current, int total);

  /// Intro page 1 animation: sample reminder card in the picture (example time and medicine).
  ///
  /// In en, this message translates to:
  /// **'8:00 AM · Take Paracetamol'**
  String get introArtReminder;

  /// Intro page 2 animation: sample medicine name shown after the scan.
  ///
  /// In en, this message translates to:
  /// **'Paracetamol 500 mg'**
  String get introArtScanResult;

  /// Intro page 3 animation: sample card a caregiver sees. 'Amma' is a person's name (mother); keep it as a name.
  ///
  /// In en, this message translates to:
  /// **'Amma took her dose'**
  String get introArtFamilyDose;

  /// Intro page 3 animation: label under the user's circle.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get introArtYou;

  /// Intro page 3 animation: label under the caregiver's circle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get introArtCaregiver;

  /// Intro page 4 title: the app has easy-to-read display modes (shown only, not chosen here).
  ///
  /// In en, this message translates to:
  /// **'Easy to read, your way'**
  String get introDisplayTitle;

  /// Intro page 4 text.
  ///
  /// In en, this message translates to:
  /// **'Bigger text or stronger colours, so every reminder is clear to read.'**
  String get introDisplayBody;

  /// Intro page 4 animation: dose line on the sample reminder card.
  ///
  /// In en, this message translates to:
  /// **'8:00 AM · 1 tablet'**
  String get introArtDose;

  /// Intro page 4 animation: button on the sample reminder card.
  ///
  /// In en, this message translates to:
  /// **'Mark as taken'**
  String get introArtMarkTaken;

  /// Intro page 4 animation: label for the Standard display mode.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get introArtModeStandard;

  /// Intro page 4 animation: label for the Elder display mode (bigger text and buttons).
  ///
  /// In en, this message translates to:
  /// **'Bigger text'**
  String get introArtModeElder;

  /// Intro page 4 animation: label for the High contrast display mode.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get introArtModeContrast;

  /// Who is it for (onboarding) title.
  ///
  /// In en, this message translates to:
  /// **'Who will use MediBela?'**
  String get whoTitle;

  /// Who is it for: text under the title.
  ///
  /// In en, this message translates to:
  /// **'We tune reminders and text size to fit.'**
  String get whoSubtitle;

  /// Who is it for: card 1 title.
  ///
  /// In en, this message translates to:
  /// **'For myself'**
  String get whoMyselfTitle;

  /// Who is it for: card 1 text.
  ///
  /// In en, this message translates to:
  /// **'Track my own medicines and records'**
  String get whoMyselfBody;

  /// Who is it for: card 2 title (the user looks after another adult).
  ///
  /// In en, this message translates to:
  /// **'For someone I care for'**
  String get whoCaregiverTitle;

  /// Who is it for: card 2 text.
  ///
  /// In en, this message translates to:
  /// **'Manage a parent, partner or relative'**
  String get whoCaregiverBody;

  /// Who is it for: card 3 title.
  ///
  /// In en, this message translates to:
  /// **'For my child'**
  String get whoChildTitle;

  /// Who is it for: card 3 text. The app never calculates doses; doses come from a clinician.
  ///
  /// In en, this message translates to:
  /// **'Simple dosing with a parent-controlled view'**
  String get whoChildBody;

  /// Your name (onboarding 4b), 'For myself' chosen: title.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get nameTitleMyself;

  /// Your name (onboarding 4b), 'For someone I care for' chosen: title.
  ///
  /// In en, this message translates to:
  /// **'What do you call them?'**
  String get nameTitleCaregiver;

  /// Your name (onboarding 4b), 'For my child' chosen: title.
  ///
  /// In en, this message translates to:
  /// **'What\'s your child\'s name?'**
  String get nameTitleChild;

  /// Your name (onboarding 4b), 'For myself' chosen: text under the title, with an example reminder (keep a common local name).
  ///
  /// In en, this message translates to:
  /// **'We use it on Home and in reminders, like “Time for your medicine, Sarah”.'**
  String get nameSubtitleMyself;

  /// Your name (onboarding 4b), 'For someone I care for' chosen: text under the title, with an example reminder (keep a common local name).
  ///
  /// In en, this message translates to:
  /// **'We use it on Home and in reminders, like “Time for Mum\'s medicine”.'**
  String get nameSubtitleCaregiver;

  /// Your name (onboarding 4b), 'For my child' chosen: text under the title, with an example reminder (keep a common local name).
  ///
  /// In en, this message translates to:
  /// **'We use it on Home and in reminders, like “Time for Mia\'s medicine”.'**
  String get nameSubtitleChild;

  /// Your name (onboarding 4b), 'For myself' chosen: placeholder in the name field.
  ///
  /// In en, this message translates to:
  /// **'Your first name'**
  String get nameHintMyself;

  /// Your name (onboarding 4b), 'For someone I care for' chosen: placeholder in the name field.
  ///
  /// In en, this message translates to:
  /// **'Their name'**
  String get nameHintCaregiver;

  /// Your name (onboarding 4b), 'For my child' chosen: placeholder in the name field.
  ///
  /// In en, this message translates to:
  /// **'Your child\'s first name'**
  String get nameHintChild;

  /// Your name: small note under the field.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Account. It stays on this phone.'**
  String get nameNote;

  /// Your name: error when the field is empty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get nameRequired;

  /// Your name: error when the name has no letters or has symbols.
  ///
  /// In en, this message translates to:
  /// **'Use letters only'**
  String get nameInvalid;

  /// Permissions (onboarding) title.
  ///
  /// In en, this message translates to:
  /// **'Allow what reminders need'**
  String get permissionsTitle;

  /// Permissions: text under the title.
  ///
  /// In en, this message translates to:
  /// **'You stay in control. Change any of these later in Settings.'**
  String get permissionsSubtitle;

  /// Permissions: row title.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotificationsTitle;

  /// Permissions: Notifications row text.
  ///
  /// In en, this message translates to:
  /// **'Alerts when a dose is due'**
  String get permissionNotificationsBody;

  /// Permissions: row title (Android only).
  ///
  /// In en, this message translates to:
  /// **'Exact alarms'**
  String get permissionExactAlarmsTitle;

  /// Permissions: Exact alarms row text.
  ///
  /// In en, this message translates to:
  /// **'So reminders ring on time'**
  String get permissionExactAlarmsBody;

  /// Permissions: row title.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get permissionCameraTitle;

  /// Permissions: Camera row text.
  ///
  /// In en, this message translates to:
  /// **'Scan medicine packs'**
  String get permissionCameraBody;

  /// Permissions: row title.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get permissionMicrophoneTitle;

  /// Permissions: Microphone row text.
  ///
  /// In en, this message translates to:
  /// **'Talk to your assistant'**
  String get permissionMicrophoneBody;

  /// Permissions: dialog title when a change must be made in the phone's Settings.
  ///
  /// In en, this message translates to:
  /// **'Change this in Settings'**
  String get permissionsSettingsTitle;

  /// Permissions: dialog text when turning a switch on but the phone won't show its prompt again.
  ///
  /// In en, this message translates to:
  /// **'Your phone won\'t ask again. To allow this, open Settings and turn it on for MediBela.'**
  String get permissionsAllowInSettings;

  /// Permissions: dialog text when turning a switch off (apps can't take a permission back).
  ///
  /// In en, this message translates to:
  /// **'To turn this off, open Settings and change it for MediBela.'**
  String get permissionsTurnOffInSettings;

  /// Permissions: dialog button that opens the phone's Settings for MediBela.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get permissionsOpenSettings;

  /// Generic Cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// Safety note (onboarding) title.
  ///
  /// In en, this message translates to:
  /// **'A helper, not a doctor'**
  String get safetyTitle;

  /// Safety note: mandatory safety text. Keep the meaning exact: no medical advice, no diagnosis, follow your doctor or pharmacist.
  ///
  /// In en, this message translates to:
  /// **'MediBela reminds you and keeps your records. It does not give medical advice or diagnose. Always follow your doctor or pharmacist.'**
  String get safetyBody;

  /// Safety note: privacy point 1.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on your phone by default'**
  String get safetyLocalData;

  /// Safety note: privacy point 2.
  ///
  /// In en, this message translates to:
  /// **'Works without internet'**
  String get safetyOffline;

  /// Safety note: privacy point 3.
  ///
  /// In en, this message translates to:
  /// **'You choose who can see your records'**
  String get safetySharing;

  /// Safety note: main button.
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get safetyUnderstand;

  /// Choose assistant (onboarding) title.
  ///
  /// In en, this message translates to:
  /// **'Pick your voice assistant'**
  String get assistantTitle;

  /// Choose assistant: text under the title.
  ///
  /// In en, this message translates to:
  /// **'It reads reminders aloud and answers questions about your schedule.'**
  String get assistantSubtitle;

  /// Choose assistant: name of the female voice. A name; transliterate, don't translate.
  ///
  /// In en, this message translates to:
  /// **'Aria'**
  String get assistantAriaName;

  /// Choose assistant: Aria's description.
  ///
  /// In en, this message translates to:
  /// **'Calm female voice'**
  String get assistantAriaVoice;

  /// Choose assistant: name of the male voice. A name; transliterate, don't translate.
  ///
  /// In en, this message translates to:
  /// **'Rohan'**
  String get assistantRohanName;

  /// Choose assistant: Rohan's description.
  ///
  /// In en, this message translates to:
  /// **'Warm male voice'**
  String get assistantRohanVoice;

  /// Choose assistant: small button that plays a voice sample.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get assistantPreview;

  /// Choose assistant: screen-reader label of the Preview button.
  ///
  /// In en, this message translates to:
  /// **'Preview {name}\'s voice'**
  String assistantPreviewLabel(String name);

  /// Choose assistant: sentence the voice says when Preview is tapped (spoken, not shown). A reminder only, no medical advice. Keep the time as digits.
  ///
  /// In en, this message translates to:
  /// **'Hi, I\'m {name}. It\'s 8 AM: time for your morning medicine.'**
  String assistantPreviewSample(String name);

  /// Choose assistant: mandatory safety footnote.
  ///
  /// In en, this message translates to:
  /// **'The assistant never gives medical advice.'**
  String get assistantNoAdvice;

  /// Account (last onboarding step) title.
  ///
  /// In en, this message translates to:
  /// **'Save your records safely'**
  String get accountTitle;

  /// Account: text under the title.
  ///
  /// In en, this message translates to:
  /// **'Create an account to back up and share with family, or skip and stay offline.'**
  String get accountSubtitle;

  /// Account: placeholder of the first field.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get accountIdentifierHint;

  /// Account: placeholder of the password field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPasswordHint;

  /// Account: button that creates the account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountCreate;

  /// Account: divider text above the Google / Apple buttons.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get accountOrContinueWith;

  /// Account: sign-in button. Brand name, keep in Latin script.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get accountGoogle;

  /// Account: sign-in button. Brand name, keep in Latin script.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get accountApple;

  /// Account: bottom button. Finishes onboarding without an account.
  ///
  /// In en, this message translates to:
  /// **'Skip, use offline'**
  String get accountSkip;

  /// Account: error when the first field is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone number'**
  String get accountIdentifierRequired;

  /// Account: error when the first field is not an email or phone number.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email or phone number'**
  String get accountIdentifierInvalid;

  /// Account: error when the password is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get accountPasswordRequired;

  /// Account: error when the password is too short.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters'**
  String accountPasswordTooShort(int min);

  /// Account: message while sign-up is not available yet.
  ///
  /// In en, this message translates to:
  /// **'Accounts aren\'t available yet. You can skip and use MediBela offline.'**
  String get accountUnavailable;

  /// Account: generic error when sign-up fails.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get accountFailed;

  /// Bottom nav: 'Home' tab label (keep short, about 10 characters).
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom nav: 'Medicines' tab label (keep short, about 10 characters).
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get navMedicines;

  /// Bottom nav: 'Store' tab label (keep short, about 10 characters).
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get navStore;

  /// Bottom nav: 'Orders' tab label (keep short, about 10 characters).
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// Bottom nav: 'Account' tab label (keep short, about 10 characters).
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'en',
    'es',
    'fr',
    'hi',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
