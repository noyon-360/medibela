// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get languageTitle => 'আপনার ভাষা বেছে নিন';

  @override
  String get languageSubtitle => 'আপনি যেকোনো সময় সেটিংসে এটি বদলাতে পারবেন।';

  @override
  String get languageSearchHint => 'ভাষা খুঁজুন';

  @override
  String get languageNoResults => 'কোনো ভাষা পাওয়া যায়নি';

  @override
  String get continueButton => 'চালিয়ে যান';

  @override
  String get languageNameEnglish => 'ইংরেজি';

  @override
  String get languageNameBangla => 'বাংলা';

  @override
  String get languageNameArabic => 'আরবি';

  @override
  String get languageNameHindi => 'হিন্দি';

  @override
  String get languageNameSpanish => 'স্প্যানিশ';

  @override
  String get languageNameFrench => 'ফরাসি';

  @override
  String get introSkip => 'এড়িয়ে যান';

  @override
  String get introNext => 'পরবর্তী';

  @override
  String get introGetStarted => 'শুরু করুন';

  @override
  String get introRemindersTitle => 'কোনো ডোজ আর বাদ পড়বে না';

  @override
  String get introRemindersBody =>
      'প্রতিটি ওষুধের জন্য কোমল রিমাইন্ডার, আর এমন স্পষ্ট অ্যালার্ম যার উপর ভরসা করা যায়।';

  @override
  String get introScanTitle => 'প্যাক স্ক্যান করুন, ওষুধটি দেখুন';

  @override
  String get introScanBody =>
      'ছবি দিয়ে ওষুধ যোগ করুন, যাতে সবসময় সঠিক ওষুধটি চিনতে পারেন।';

  @override
  String get introFamilyTitle => 'পরিবারকে সঙ্গে নিয়ে যত্ন';

  @override
  String get introFamilyBody =>
      'একজন যত্নকারীর সাথে শেয়ার করুন, যাতে প্রয়োজনের সময় কেউ পাশে থাকে।';

  @override
  String introPageLabel(int current, int total) {
    return '$totalটির মধ্যে $current নম্বর পৃষ্ঠা';
  }

  @override
  String get introArtReminder => 'সকাল 8:00 · প্যারাসিটামল খান';

  @override
  String get introArtScanResult => 'প্যারাসিটামল 500 mg';

  @override
  String get introArtFamilyDose => 'আম্মা ওষুধ খেয়েছেন';

  @override
  String get introArtYou => 'আপনি';

  @override
  String get introArtCaregiver => 'যত্নকারী';
}
