// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get languageTitle => 'اختر لغتك';

  @override
  String get languageSubtitle => 'يمكنك تغيير ذلك في أي وقت من الإعدادات.';

  @override
  String get languageSearchHint => 'ابحث عن لغة';

  @override
  String get languageNoResults => 'لم يتم العثور على أي لغة';

  @override
  String get continueButton => 'متابعة';

  @override
  String get languageNameEnglish => 'الإنجليزية';

  @override
  String get languageNameBangla => 'البنغالية';

  @override
  String get languageNameArabic => 'العربية';

  @override
  String get languageNameHindi => 'الهندية';

  @override
  String get languageNameSpanish => 'الإسبانية';

  @override
  String get languageNameFrench => 'الفرنسية';

  @override
  String get introSkip => 'تخطَّ';

  @override
  String get introNext => 'التالي';

  @override
  String get introGetStarted => 'ابدأ الآن';

  @override
  String get introRemindersTitle => 'لا تفوّت أي جرعة';

  @override
  String get introRemindersBody =>
      'تذكيرات لطيفة لكل دواء، مع منبّه واضح يمكنك الاعتماد عليه.';

  @override
  String get introScanTitle => 'امسح العلبة وتعرّف على الدواء';

  @override
  String get introScanBody =>
      'أضف أدويتك بصورة لتتعرّف دائمًا على الدواء الصحيح.';

  @override
  String get introFamilyTitle => 'رعاية تشمل العائلة';

  @override
  String get introFamilyBody =>
      'شارك مع مقدّم رعاية ليكون أحدٌ بجانبك عندما تحتاجه.';

  @override
  String introPageLabel(int current, int total) {
    return 'الصفحة $current من $total';
  }

  @override
  String get introArtReminder => '8:00 ص · تناول باراسيتامول';

  @override
  String get introArtScanResult => 'باراسيتامول 500 ملغ';

  @override
  String get introArtFamilyDose => 'أمّا تناولت جرعتها';

  @override
  String get introArtYou => 'أنت';

  @override
  String get introArtCaregiver => 'مقدّم الرعاية';
}
