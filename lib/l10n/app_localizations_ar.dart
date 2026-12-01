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

  @override
  String get introDisplayTitle => 'سهل القراءة، كما تحب';

  @override
  String get introDisplayBody =>
      'نص أكبر أو ألوان أوضح، ليكون كل تذكير واضحًا عند القراءة.';

  @override
  String get introArtDose => '8:00 ص · قرص واحد';

  @override
  String get introArtMarkTaken => 'تم تناولها';

  @override
  String get introArtModeStandard => 'عادي';

  @override
  String get introArtModeElder => 'نص أكبر';

  @override
  String get introArtModeContrast => 'تباين عالٍ';

  @override
  String get whoTitle => 'من سيستخدم MediBela؟';

  @override
  String get whoSubtitle => 'سنضبط التذكيرات وحجم النص بما يناسبك.';

  @override
  String get whoMyselfTitle => 'لنفسي';

  @override
  String get whoMyselfBody => 'متابعة أدويتي وسجلاتي';

  @override
  String get whoCaregiverTitle => 'لشخص أرعاه';

  @override
  String get whoCaregiverBody =>
      'إدارة أدوية أحد الوالدين أو الشريك أو أحد الأقارب';

  @override
  String get whoChildTitle => 'لطفلي';

  @override
  String get whoChildBody => 'جرعات بسيطة مع عرض يتحكم فيه الوالدان';

  @override
  String get nameTitleMyself => 'بماذا نناديك؟';

  @override
  String get nameTitleCaregiver => 'بماذا تنادي من ترعاه؟';

  @override
  String get nameTitleChild => 'ما اسم طفلك؟';

  @override
  String get nameSubtitleMyself =>
      'نستخدمه في الشاشة الرئيسية وفي التذكيرات، مثل «حان وقت دوائك يا سارة».';

  @override
  String get nameSubtitleCaregiver =>
      'نستخدمه في الشاشة الرئيسية وفي التذكيرات، مثل «حان وقت دواء أمي».';

  @override
  String get nameSubtitleChild =>
      'نستخدمه في الشاشة الرئيسية وفي التذكيرات، مثل «حان وقت دواء نور».';

  @override
  String get nameHintMyself => 'اسمك الأول';

  @override
  String get nameHintCaregiver => 'اسم من ترعاه';

  @override
  String get nameHintChild => 'الاسم الأول لطفلك';

  @override
  String get nameNote =>
      'يمكنك تغييره لاحقًا من الحساب. يبقى على هذا الهاتف فقط.';

  @override
  String get nameRequired => 'يُرجى إدخال اسمك';

  @override
  String get nameInvalid => 'استخدم الحروف فقط';

  @override
  String get permissionsTitle => 'اسمح بما تحتاجه التذكيرات';

  @override
  String get permissionsSubtitle =>
      'أنت المتحكم. يمكنك تغيير أي منها لاحقًا من الإعدادات.';

  @override
  String get permissionNotificationsTitle => 'الإشعارات';

  @override
  String get permissionNotificationsBody => 'تنبيهات عند موعد الجرعة';

  @override
  String get permissionExactAlarmsTitle => 'منبهات دقيقة';

  @override
  String get permissionExactAlarmsBody => 'لكي ترن التذكيرات في وقتها';

  @override
  String get permissionCameraTitle => 'الكاميرا';

  @override
  String get permissionCameraBody => 'مسح عبوات الأدوية';

  @override
  String get permissionMicrophoneTitle => 'الميكروفون';

  @override
  String get permissionMicrophoneBody => 'تحدث إلى مساعدك';

  @override
  String get permissionsSettingsTitle => 'غيّر هذا من الإعدادات';

  @override
  String get permissionsAllowInSettings =>
      'لن يسألك هاتفك مرة أخرى. للسماح بذلك، افتح الإعدادات وفعّله لتطبيق MediBela.';

  @override
  String get permissionsTurnOffInSettings =>
      'لإيقاف هذا، افتح الإعدادات وغيّره لتطبيق MediBela.';

  @override
  String get permissionsOpenSettings => 'فتح الإعدادات';

  @override
  String get cancelButton => 'إلغاء';

  @override
  String get safetyTitle => 'مساعد، وليس طبيبًا';

  @override
  String get safetyBody =>
      'يذكّرك MediBela ويحفظ سجلاتك. لا يقدّم نصيحة طبية ولا يشخّص الأمراض. اتبع دائمًا تعليمات طبيبك أو الصيدلي.';

  @override
  String get safetyLocalData => 'تبقى بياناتك على هاتفك افتراضيًا';

  @override
  String get safetyOffline => 'يعمل بدون إنترنت';

  @override
  String get safetySharing => 'أنت من يختار من يرى سجلاتك';

  @override
  String get safetyUnderstand => 'فهمت';

  @override
  String get assistantTitle => 'اختر مساعدك الصوتي';

  @override
  String get assistantSubtitle =>
      'يقرأ التذكيرات بصوت عالٍ ويجيب عن أسئلتك حول مواعيدك.';

  @override
  String get assistantAriaName => 'آريا';

  @override
  String get assistantAriaVoice => 'صوت أنثوي هادئ';

  @override
  String get assistantRohanName => 'روهان';

  @override
  String get assistantRohanVoice => 'صوت ذكوري دافئ';

  @override
  String get assistantPreview => 'استماع';

  @override
  String assistantPreviewLabel(String name) {
    return 'استمع إلى صوت $name';
  }

  @override
  String assistantPreviewSample(String name) {
    return 'مرحبًا، أنا $name. الساعة 8 صباحًا، حان وقت دواء الصباح.';
  }

  @override
  String get assistantNoAdvice => 'لا يقدّم المساعد نصيحة طبية أبدًا.';

  @override
  String get accountTitle => 'احفظ سجلاتك بأمان';

  @override
  String get accountSubtitle =>
      'أنشئ حسابًا للنسخ الاحتياطي والمشاركة مع العائلة، أو تخطَّ هذه الخطوة وابقَ دون اتصال.';

  @override
  String get accountIdentifierHint => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get accountPasswordHint => 'كلمة المرور';

  @override
  String get accountCreate => 'إنشاء حساب';

  @override
  String get accountOrContinueWith => 'أو تابع باستخدام';

  @override
  String get accountGoogle => 'Google';

  @override
  String get accountApple => 'Apple';

  @override
  String get accountSkip => 'تخطَّ واستخدمه دون اتصال';

  @override
  String get accountIdentifierRequired => 'أدخل بريدك الإلكتروني أو رقم هاتفك';

  @override
  String get accountIdentifierInvalid =>
      'أدخل بريدًا إلكترونيًا أو رقم هاتف صحيحًا';

  @override
  String get accountPasswordRequired => 'أدخل كلمة مرور';

  @override
  String accountPasswordTooShort(int min) {
    return 'استخدم $min أحرف على الأقل';
  }

  @override
  String get accountUnavailable =>
      'الحسابات غير متاحة بعد. يمكنك التخطي واستخدام MediBela دون اتصال.';

  @override
  String get accountFailed => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMedicines => 'الأدوية';

  @override
  String get navStore => 'المتجر';

  @override
  String get navOrders => 'الطلبات';

  @override
  String get navAccount => 'الحساب';
}
