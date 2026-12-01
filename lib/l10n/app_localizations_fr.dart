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

  @override
  String get introDisplayTitle => 'Facile à lire, à votre façon';

  @override
  String get introDisplayBody =>
      'Un texte plus grand ou des couleurs plus marquées, pour lire chaque rappel sans effort.';

  @override
  String get introArtDose => '8 h 00 · 1 comprimé';

  @override
  String get introArtMarkTaken => 'Marquer comme pris';

  @override
  String get introArtModeStandard => 'Standard';

  @override
  String get introArtModeElder => 'Texte plus grand';

  @override
  String get introArtModeContrast => 'Contraste élevé';

  @override
  String get whoTitle => 'Qui va utiliser MediBela ?';

  @override
  String get whoSubtitle => 'Nous adaptons les rappels et la taille du texte.';

  @override
  String get whoMyselfTitle => 'Pour moi';

  @override
  String get whoMyselfBody => 'Suivre mes propres médicaments et dossiers';

  @override
  String get whoCaregiverTitle => 'Pour un proche que j\'aide';

  @override
  String get whoCaregiverBody => 'Gérer un parent, un conjoint ou un proche';

  @override
  String get whoChildTitle => 'Pour mon enfant';

  @override
  String get whoChildBody =>
      'Des prises simples, avec un affichage contrôlé par les parents';

  @override
  String get nameTitleMyself => 'Comment vous appeler ?';

  @override
  String get nameTitleCaregiver => 'Comment l’appelez-vous ?';

  @override
  String get nameTitleChild => 'Quel est le prénom de votre enfant ?';

  @override
  String get nameSubtitleMyself =>
      'Nous l’utilisons sur l’accueil et dans les rappels, comme « C’est l’heure de votre médicament, Marie ».';

  @override
  String get nameSubtitleCaregiver =>
      'Nous l’utilisons sur l’accueil et dans les rappels, comme « C’est l’heure du médicament de Maman ».';

  @override
  String get nameSubtitleChild =>
      'Nous l’utilisons sur l’accueil et dans les rappels, comme « C’est l’heure du médicament de Léo ».';

  @override
  String get nameHintMyself => 'Votre prénom';

  @override
  String get nameHintCaregiver => 'Son prénom';

  @override
  String get nameHintChild => 'Prénom de votre enfant';

  @override
  String get nameNote =>
      'Vous pourrez le modifier plus tard dans Compte. Il reste sur ce téléphone.';

  @override
  String get nameRequired => 'Saisissez votre prénom';

  @override
  String get nameInvalid => 'Utilisez uniquement des lettres';

  @override
  String get permissionsTitle => 'Autorisez ce dont les rappels ont besoin';

  @override
  String get permissionsSubtitle =>
      'Vous gardez le contrôle. Modifiez-les plus tard dans les Réglages.';

  @override
  String get permissionNotificationsTitle => 'Notifications';

  @override
  String get permissionNotificationsBody => 'Alertes quand une prise est due';

  @override
  String get permissionExactAlarmsTitle => 'Alarmes exactes';

  @override
  String get permissionExactAlarmsBody =>
      'Pour que les rappels sonnent à l\'heure';

  @override
  String get permissionCameraTitle => 'Appareil photo';

  @override
  String get permissionCameraBody => 'Scanner les boîtes de médicaments';

  @override
  String get permissionMicrophoneTitle => 'Microphone';

  @override
  String get permissionMicrophoneBody => 'Parlez à votre assistant';

  @override
  String get permissionsSettingsTitle => 'Modifier dans les Réglages';

  @override
  String get permissionsAllowInSettings =>
      'Votre téléphone ne demandera plus. Pour l\'autoriser, ouvrez les Réglages et activez-le pour MediBela.';

  @override
  String get permissionsTurnOffInSettings =>
      'Pour le désactiver, ouvrez les Réglages et modifiez-le pour MediBela.';

  @override
  String get permissionsOpenSettings => 'Ouvrir les Réglages';

  @override
  String get cancelButton => 'Annuler';

  @override
  String get safetyTitle => 'Un assistant, pas un médecin';

  @override
  String get safetyBody =>
      'MediBela vous rappelle vos prises et garde vos dossiers. Il ne donne pas d\'avis médical et ne pose pas de diagnostic. Suivez toujours votre médecin ou votre pharmacien.';

  @override
  String get safetyLocalData =>
      'Par défaut, vos données restent sur votre téléphone';

  @override
  String get safetyOffline => 'Fonctionne sans internet';

  @override
  String get safetySharing => 'Vous choisissez qui peut voir vos dossiers';

  @override
  String get safetyUnderstand => 'J\'ai compris';

  @override
  String get assistantTitle => 'Choisissez votre assistant vocal';

  @override
  String get assistantSubtitle =>
      'Il lit les rappels à voix haute et répond aux questions sur votre planning.';

  @override
  String get assistantAriaName => 'Aria';

  @override
  String get assistantAriaVoice => 'Voix féminine calme';

  @override
  String get assistantRohanName => 'Rohan';

  @override
  String get assistantRohanVoice => 'Voix masculine chaleureuse';

  @override
  String get assistantPreview => 'Écouter';

  @override
  String assistantPreviewLabel(String name) {
    return 'Écouter la voix de $name';
  }

  @override
  String assistantPreviewSample(String name) {
    return 'Bonjour, je suis $name. Il est 8 h : c\'est l\'heure de votre médicament du matin.';
  }

  @override
  String get assistantNoAdvice =>
      'L\'assistant ne donne jamais d\'avis médical.';

  @override
  String get accountTitle => 'Sauvegardez vos dossiers en sécurité';

  @override
  String get accountSubtitle =>
      'Créez un compte pour sauvegarder et partager avec vos proches, ou passez et restez hors ligne.';

  @override
  String get accountIdentifierHint => 'E-mail ou numéro de téléphone';

  @override
  String get accountPasswordHint => 'Mot de passe';

  @override
  String get accountCreate => 'Créer un compte';

  @override
  String get accountOrContinueWith => 'ou continuer avec';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountApple => 'Apple';

  @override
  String get accountSkip => 'Passer, utiliser hors ligne';

  @override
  String get accountIdentifierRequired =>
      'Saisissez votre e-mail ou numéro de téléphone';

  @override
  String get accountIdentifierInvalid =>
      'Saisissez un e-mail ou un numéro de téléphone valide';

  @override
  String get accountPasswordRequired => 'Saisissez un mot de passe';

  @override
  String accountPasswordTooShort(int min) {
    return 'Utilisez au moins $min caractères';
  }

  @override
  String get accountUnavailable =>
      'Les comptes ne sont pas encore disponibles. Vous pouvez passer et utiliser MediBela hors ligne.';

  @override
  String get accountFailed => 'Une erreur s\'est produite. Réessayez.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navMedicines => 'Médicaments';

  @override
  String get navStore => 'Boutique';

  @override
  String get navOrders => 'Commandes';

  @override
  String get navAccount => 'Compte';
}
