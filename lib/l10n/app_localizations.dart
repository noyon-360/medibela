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
