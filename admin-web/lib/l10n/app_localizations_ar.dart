// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'إدارة ماسح المنتجات';

  @override
  String get loginTitle => 'تسجيل دخول المسؤول';

  @override
  String get email => 'عنوان البريد الإلكتروني';

  @override
  String get emailRequired => 'عنوان البريد الإلكتروني مطلوب';

  @override
  String get emailInvalid => 'عنوان البريد الإلكتروني غير صالح';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get dashboard => 'لوحة التحكم';

  @override
  String get dashboardHint => 'انقر على إحدى الإحصاءات لعرض التفاصيل.';

  @override
  String get products => 'المنتجات';

  @override
  String get users => 'المستخدمون';

  @override
  String get submissions => 'الطلبات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get noResults => 'لا توجد نتائج.';

  @override
  String get previousPage => 'الصفحة السابقة';

  @override
  String get nextPage => 'الصفحة التالية';

  @override
  String pageIndicator(Object page, Object pages) {
    return 'الصفحة $page / $pages';
  }

  @override
  String get searchProduct => 'البحث عن منتج';

  @override
  String get search => 'بحث';

  @override
  String get searchUser => 'البحث حسب البريد الإلكتروني';

  @override
  String barcode(Object barcode) {
    return 'الرمز الشريطي: $barcode';
  }

  @override
  String get administrator => 'مسؤول';

  @override
  String get user => 'مستخدم';

  @override
  String registeredOn(Object date) {
    return 'سجل في $date';
  }

  @override
  String get all => 'الكل';

  @override
  String get pending => 'قيد الانتظار';

  @override
  String get approved => 'تمت الموافقة';

  @override
  String get rejected => 'مرفوضة';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusApproved => 'تمت الموافقة';

  @override
  String get statusRejected => 'مرفوضة';

  @override
  String rejectionReason(Object reason) {
    return 'السبب: $reason';
  }

  @override
  String get profileTitle => 'الملف الشخصي للمسؤول';

  @override
  String get profileEmail => 'عنوان البريد الإلكتروني';

  @override
  String get profileId => 'المعرف';

  @override
  String get profileRole => 'الدور';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get pendingSubmissions => 'الطلبات قيد الانتظار';

  @override
  String get approvedSubmissions => 'الطلبات المقبولة';

  @override
  String get rejectedSubmissions => 'الطلبات المرفوضة';

  @override
  String get language => 'اللغة';

  @override
  String get french => 'Français';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get notAdmin => 'هذه الواجهة مخصصة للمسؤولين فقط.';

  @override
  String get invalidCredentials => 'بيانات الاعتماد غير صالحة.';

  @override
  String get serverError => 'خطأ في الخادم.';

  @override
  String get networkError => 'تعذر الاتصال بالخادم.';

  @override
  String get sessionError => 'تعذر التحقق من الجلسة.';

  @override
  String get approve => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get approveConfirmation => 'هل تريد قبول هذا الطلب؟';

  @override
  String get rejectConfirmation => 'هل تريد رفض هذا الطلب؟';

  @override
  String get rejectionReasonLabel => 'سبب الرفض';

  @override
  String get cancel => 'إلغاء';

  @override
  String get approveSuccess => 'تم قبول الطلب.';

  @override
  String get rejectSuccess => 'تم رفض الطلب.';

  @override
  String get actionError => 'تعذر معالجة هذا الطلب.';
}
