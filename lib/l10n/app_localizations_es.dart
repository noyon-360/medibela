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

  @override
  String get introDisplayTitle => 'Fácil de leer, a tu manera';

  @override
  String get introDisplayBody =>
      'Texto más grande o colores más intensos, para leer bien cada recordatorio.';

  @override
  String get introArtDose => '8:00 a. m. · 1 comprimido';

  @override
  String get introArtMarkTaken => 'Marcar como tomada';

  @override
  String get introArtModeStandard => 'Estándar';

  @override
  String get introArtModeElder => 'Texto más grande';

  @override
  String get introArtModeContrast => 'Alto contraste';

  @override
  String get whoTitle => '¿Quién usará MediBela?';

  @override
  String get whoSubtitle =>
      'Ajustamos los recordatorios y el tamaño del texto a tu medida.';

  @override
  String get whoMyselfTitle => 'Para mí';

  @override
  String get whoMyselfBody => 'Llevar mis propios medicamentos y registros';

  @override
  String get whoCaregiverTitle => 'Para alguien a quien cuido';

  @override
  String get whoCaregiverBody => 'Gestionar a un padre, pareja o familiar';

  @override
  String get whoChildTitle => 'Para mi hijo o hija';

  @override
  String get whoChildBody =>
      'Dosis sencillas con una vista controlada por los padres';

  @override
  String get nameTitleMyself => '¿Cómo te llamamos?';

  @override
  String get nameTitleCaregiver => '¿Cómo le llamas?';

  @override
  String get nameTitleChild => '¿Cómo se llama tu hijo o hija?';

  @override
  String get nameSubtitleMyself =>
      'Lo usamos en Inicio y en los recordatorios, como “Hora de tu medicina, Ana”.';

  @override
  String get nameSubtitleCaregiver =>
      'Lo usamos en Inicio y en los recordatorios, como “Hora de la medicina de mamá”.';

  @override
  String get nameSubtitleChild =>
      'Lo usamos en Inicio y en los recordatorios, como “Hora de la medicina de Sofi”.';

  @override
  String get nameHintMyself => 'Tu nombre';

  @override
  String get nameHintCaregiver => 'Su nombre';

  @override
  String get nameHintChild => 'Nombre de tu hijo o hija';

  @override
  String get nameNote =>
      'Puedes cambiarlo luego en Cuenta. Se queda en este teléfono.';

  @override
  String get nameRequired => 'Escribe tu nombre';

  @override
  String get nameInvalid => 'Usa solo letras';

  @override
  String get permissionsTitle => 'Permite lo que necesitan los recordatorios';

  @override
  String get permissionsSubtitle =>
      'Tú decides. Puedes cambiar cualquiera más tarde en Ajustes.';

  @override
  String get permissionNotificationsTitle => 'Notificaciones';

  @override
  String get permissionNotificationsBody => 'Avisos cuando toca una dosis';

  @override
  String get permissionExactAlarmsTitle => 'Alarmas exactas';

  @override
  String get permissionExactAlarmsBody =>
      'Para que los recordatorios suenen a tiempo';

  @override
  String get permissionCameraTitle => 'Cámara';

  @override
  String get permissionCameraBody => 'Escanear envases de medicamentos';

  @override
  String get permissionMicrophoneTitle => 'Micrófono';

  @override
  String get permissionMicrophoneBody => 'Habla con tu asistente';

  @override
  String get permissionsSettingsTitle => 'Cámbialo en Ajustes';

  @override
  String get permissionsAllowInSettings =>
      'Tu teléfono no volverá a preguntar. Para permitirlo, abre Ajustes y actívalo para MediBela.';

  @override
  String get permissionsTurnOffInSettings =>
      'Para desactivarlo, abre Ajustes y cámbialo para MediBela.';

  @override
  String get permissionsOpenSettings => 'Abrir Ajustes';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get safetyTitle => 'Una ayuda, no un médico';

  @override
  String get safetyBody =>
      'MediBela te recuerda tus tomas y guarda tus registros. No da consejos médicos ni hace diagnósticos. Sigue siempre las indicaciones de tu médico o farmacéutico.';

  @override
  String get safetyLocalData =>
      'Por defecto, tus datos se quedan en tu teléfono';

  @override
  String get safetyOffline => 'Funciona sin internet';

  @override
  String get safetySharing => 'Tú eliges quién puede ver tus registros';

  @override
  String get safetyUnderstand => 'Entendido';

  @override
  String get assistantTitle => 'Elige tu asistente de voz';

  @override
  String get assistantSubtitle =>
      'Lee los recordatorios en voz alta y responde preguntas sobre tu horario.';

  @override
  String get assistantAriaName => 'Aria';

  @override
  String get assistantAriaVoice => 'Voz femenina tranquila';

  @override
  String get assistantRohanName => 'Rohan';

  @override
  String get assistantRohanVoice => 'Voz masculina cálida';

  @override
  String get assistantPreview => 'Escuchar';

  @override
  String assistantPreviewLabel(String name) {
    return 'Escuchar la voz de $name';
  }

  @override
  String assistantPreviewSample(String name) {
    return 'Hola, soy $name. Son las 8 de la mañana: es hora de tu medicina de la mañana.';
  }

  @override
  String get assistantNoAdvice => 'El asistente nunca da consejos médicos.';

  @override
  String get accountTitle => 'Guarda tus registros de forma segura';

  @override
  String get accountSubtitle =>
      'Crea una cuenta para hacer copias de seguridad y compartir con tu familia, o sáltalo y sigue sin conexión.';

  @override
  String get accountIdentifierHint => 'Correo o número de teléfono';

  @override
  String get accountPasswordHint => 'Contraseña';

  @override
  String get accountCreate => 'Crear cuenta';

  @override
  String get accountOrContinueWith => 'o continúa con';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountApple => 'Apple';

  @override
  String get accountSkip => 'Omitir y usar sin conexión';

  @override
  String get accountIdentifierRequired =>
      'Escribe tu correo o número de teléfono';

  @override
  String get accountIdentifierInvalid =>
      'Escribe un correo o número de teléfono válido';

  @override
  String get accountPasswordRequired => 'Escribe una contraseña';

  @override
  String accountPasswordTooShort(int min) {
    return 'Usa al menos $min caracteres';
  }

  @override
  String get accountUnavailable =>
      'Las cuentas aún no están disponibles. Puedes omitir este paso y usar MediBela sin conexión.';

  @override
  String get accountFailed => 'Algo salió mal. Inténtalo de nuevo.';

  @override
  String get navHome => 'Inicio';

  @override
  String get navMedicines => 'Medicinas';

  @override
  String get navStore => 'Tienda';

  @override
  String get navOrders => 'Pedidos';

  @override
  String get navAccount => 'Cuenta';
}
