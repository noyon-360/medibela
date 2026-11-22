// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get languageTitle => 'Choisissez votre langue';

  @override
  String get languageSubtitle =>
      'Vous pouvez la modifier à tout moment dans les Réglages.';

  @override
  String get languageSearchHint => 'Rechercher une langue';

  @override
  String get languageNoResults => 'Aucune langue trouvée';

  @override
  String get continueButton => 'Continuer';

  @override
  String get languageNameEnglish => 'Anglais';

  @override
  String get languageNameBangla => 'Bengali';

  @override
  String get languageNameArabic => 'Arabe';

  @override
  String get languageNameHindi => 'Hindi';

  @override
  String get languageNameSpanish => 'Espagnol';

  @override
  String get languageNameFrench => 'Français';

  @override
  String get introSkip => 'Passer';

  @override
  String get introNext => 'Suivant';

  @override
  String get introGetStarted => 'Commencer';

  @override
  String get introRemindersTitle => 'Ne manquez plus aucune dose';

  @override
  String get introRemindersBody =>
      'Des rappels doux pour chaque médicament, avec une alarme claire sur laquelle compter.';

  @override
  String get introScanTitle => 'Scannez la boîte, voyez le médicament';

  @override
  String get introScanBody =>
      'Ajoutez vos médicaments en photo pour toujours reconnaître le bon.';

  @override
  String get introFamilyTitle => 'Des soins qui incluent la famille';

  @override
  String get introFamilyBody =>
      'Partagez avec un aidant pour que quelqu\'un soit là quand vous en avez besoin.';

  @override
  String introPageLabel(int current, int total) {
    return 'Page $current sur $total';
  }

  @override
  String get introArtReminder => '8 h 00 · Prenez du paracétamol';

  @override
  String get introArtScanResult => 'Paracétamol 500 mg';

  @override
  String get introArtFamilyDose => 'Amma a pris sa dose';

  @override
  String get introArtYou => 'Vous';

  @override
  String get introArtCaregiver => 'Aidant';
}
