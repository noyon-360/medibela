// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get languageTitle => 'अपनी भाषा चुनें';

  @override
  String get languageSubtitle => 'आप इसे कभी भी सेटिंग्स में बदल सकते हैं।';

  @override
  String get languageSearchHint => 'भाषा खोजें';

  @override
  String get languageNoResults => 'कोई भाषा नहीं मिली';

  @override
  String get continueButton => 'जारी रखें';

  @override
  String get languageNameEnglish => 'अंग्रेज़ी';

  @override
  String get languageNameBangla => 'बांग्ला';

  @override
  String get languageNameArabic => 'अरबी';

  @override
  String get languageNameHindi => 'हिन्दी';

  @override
  String get languageNameSpanish => 'स्पेनिश';

  @override
  String get languageNameFrench => 'फ़्रेंच';

  @override
  String get introSkip => 'छोड़ें';

  @override
  String get introNext => 'आगे';

  @override
  String get introGetStarted => 'शुरू करें';

  @override
  String get introRemindersTitle => 'कोई खुराक न छूटे';

  @override
  String get introRemindersBody =>
      'हर दवा के लिए हल्के रिमाइंडर, और एक साफ़ अलार्म जिस पर आप भरोसा कर सकें।';

  @override
  String get introScanTitle => 'पैक स्कैन करें, दवा देखें';

  @override
  String get introScanBody =>
      'फ़ोटो से दवाएँ जोड़ें ताकि आप हमेशा सही दवा पहचान सकें।';

  @override
  String get introFamilyTitle => 'देखभाल जिसमें परिवार शामिल है';

  @override
  String get introFamilyBody =>
      'किसी देखभालकर्ता के साथ साझा करें ताकि ज़रूरत पड़ने पर कोई साथ हो।';

  @override
  String introPageLabel(int current, int total) {
    return '$total में से पेज $current';
  }

  @override
  String get introArtReminder => 'सुबह 8:00 · पैरासिटामोल लें';

  @override
  String get introArtScanResult => 'पैरासिटामोल 500 mg';

  @override
  String get introArtFamilyDose => 'अम्मा ने अपनी खुराक ले ली';

  @override
  String get introArtYou => 'आप';

  @override
  String get introArtCaregiver => 'देखभालकर्ता';
}
