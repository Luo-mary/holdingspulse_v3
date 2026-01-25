// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'HoldingsPulse';

  @override
  String get home => 'الرئيسية';

  @override
  String get settings => 'الإعدادات';

  @override
  String get addInvestorToTrack => 'أضف مستثمراً للمتابعة';

  @override
  String get recommendedInvestors => 'مستثمرون موصى بهم';

  @override
  String get shuffle => 'خلط';

  @override
  String get featuredInvestor => 'مستثمر مميز';

  @override
  String get disclaimer => 'للأغراض التعليمية فقط. ليست نصيحة استثمارية.';

  @override
  String get manageAccountPreferences => 'إدارة حسابك وتفضيلاتك';

  @override
  String get freePlan => 'مجاني';

  @override
  String get upgradeToPro => 'الترقية إلى Pro';

  @override
  String get upgradeDescription =>
      'راقب حتى 10 مستثمرين، تنبيهات فورية، ملخصات ذكاء اصطناعي متقدمة';

  @override
  String perMonth(String price) {
    return '$price/شهر';
  }

  @override
  String perYear(String price) {
    return '$price/سنة';
  }

  @override
  String get account => 'الحساب';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get notificationEmails => 'رسائل الإشعارات';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get language => 'اللغة';

  @override
  String get timezone => 'المنطقة الزمنية';

  @override
  String get support => 'الدعم';

  @override
  String get helpCenter => 'مركز المساعدة';

  @override
  String get sendFeedback => 'إرسال ملاحظات';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get selectLanguage => 'اختر اللغة';

  @override
  String get selectTimezone => 'اختر المنطقة الزمنية';

  @override
  String get searchTimezones => 'البحث عن المناطق الزمنية...';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get name => 'الاسم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String get atLeast8Characters => '8 أحرف على الأقل';

  @override
  String get addInvestor => 'إضافة مستثمر';

  @override
  String get searchByInvestorName => 'البحث باسم المستثمر...';

  @override
  String get searchForInvestors => 'البحث عن مستثمرين';

  @override
  String get trySearching => 'جرب \"ARK\" أو \"Berkshire\" أو \"Bridgewater\"';

  @override
  String noInvestorsFound(String query) {
    return 'لم يتم العثور على مستثمرين لـ \"$query\"';
  }

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String get trackingLimitReached => 'تم الوصول إلى حد المتابعة';

  @override
  String get upgrade => 'ترقية';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get register => 'التسجيل';

  @override
  String get forgotPassword => 'نسيت كلمة المرور';

  @override
  String get password => 'كلمة المرور';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get etfManager => 'مدير ETF';

  @override
  String get hedgeFund => 'صندوق تحوط';

  @override
  String get individual => 'مستثمر فردي';

  @override
  String get unknown => 'غير معروف';

  @override
  String get featured => 'مميز';

  @override
  String get institutional => 'مؤسسي';

  @override
  String get insider => 'من الداخل';

  @override
  String get dailyEtf => 'ETF يومي';

  @override
  String get sec13f => 'SEC 13F';

  @override
  String get nPort => 'N-PORT';

  @override
  String get form4 => 'Form 4';

  @override
  String get transparencyHigh => 'شفافية عالية';

  @override
  String get transparencyMedium => 'شفافية متوسطة';

  @override
  String get transparencyLow => 'شفافية منخفضة';

  @override
  String get unlockAiInsights => 'افتح رؤى الذكاء الاصطناعي';

  @override
  String get getAiPoweredAnalysis =>
      'احصل على تحليلات وتنبيهات مدعومة بالذكاء الاصطناعي';

  @override
  String get pro => 'PRO';

  @override
  String get navigation => 'التنقل';

  @override
  String get liveTracking => 'تتبع مباشر';

  @override
  String get landingHeadline => 'تتبع ما يشتريه كبار المستثمرين';

  @override
  String get landingSubheadline =>
      'راقب حيازات المؤسسات في الوقت الفعلي. صناديق ARK ETF، ملفات 13F، ورؤى مدعومة بالذكاء الاصطناعي مباشرة إلى بريدك.';

  @override
  String get startFreeTrial => 'ابدأ التجربة المجانية';

  @override
  String get viewDemo => 'عرض التجريبي';

  @override
  String get realTimeUpdates => 'تحديثات فورية';

  @override
  String get realTimeUpdatesDesc => 'صفقات ARK ETF اليومية وملفات 13F الفصلية';

  @override
  String get aiPoweredInsights => 'رؤى الذكاء الاصطناعي';

  @override
  String get aiPoweredInsightsDesc =>
      'افهم لماذا يتخذ كبار المستثمرين قراراتهم';

  @override
  String get smartAlerts => 'تنبيهات ذكية';

  @override
  String get smartAlertsDesc => 'احصل على إشعارات عند تغير قائمة المتابعة';

  @override
  String get trustedByInvestors => 'موثوق من قبل أكثر من 10,000 مستثمر';

  @override
  String get bankGradeSecurity => 'أمان بمستوى البنوك';

  @override
  String get realTimeData => 'بيانات فورية';

  @override
  String get notFinancialAdvice =>
      'ليست نصيحة مالية. البيانات مقدمة لأغراض إعلامية فقط.';

  @override
  String get signIn => 'تسجيل الدخول';
}
