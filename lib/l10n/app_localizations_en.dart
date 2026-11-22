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
}
