// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get languageTitle => 'Elige tu idioma';

  @override
  String get languageSubtitle => 'Puedes cambiarlo cuando quieras en Ajustes.';

  @override
  String get languageSearchHint => 'Buscar idioma';

  @override
  String get languageNoResults => 'No se encontró ningún idioma';

  @override
  String get continueButton => 'Continuar';

  @override
  String get languageNameEnglish => 'Inglés';

  @override
  String get languageNameBangla => 'Bengalí';

  @override
  String get languageNameArabic => 'Árabe';

  @override
  String get languageNameHindi => 'Hindi';

  @override
  String get languageNameSpanish => 'Español';

  @override
  String get languageNameFrench => 'Francés';

  @override
  String get introSkip => 'Omitir';

  @override
  String get introNext => 'Siguiente';

  @override
  String get introGetStarted => 'Empezar';

  @override
  String get introRemindersTitle => 'No te saltes ninguna dosis';

  @override
  String get introRemindersBody =>
      'Recordatorios suaves para cada medicamento, con una alarma clara en la que puedes confiar.';

  @override
  String get introScanTitle => 'Escanea el envase, ve el medicamento';

  @override
  String get introScanBody =>
      'Añade medicamentos con una foto para reconocer siempre el correcto.';

  @override
  String get introFamilyTitle => 'Un cuidado que incluye a la familia';

  @override
  String get introFamilyBody =>
      'Compártelo con un cuidador para que alguien esté ahí cuando lo necesites.';

  @override
  String introPageLabel(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get introArtReminder => '8:00 a. m. · Toma paracetamol';

  @override
  String get introArtScanResult => 'Paracetamol 500 mg';

  @override
  String get introArtFamilyDose => 'Amma tomó su dosis';

  @override
  String get introArtYou => 'Tú';

  @override
  String get introArtCaregiver => 'Cuidador';
}
