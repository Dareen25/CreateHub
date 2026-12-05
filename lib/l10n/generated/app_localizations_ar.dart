// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'كريت هَب';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get searchHint => 'ابحث عن منتجات أو فنانين أو أدوات…';

  @override
  String get filters => 'التصفية';

  @override
  String get heroTitle => 'أدوات رائعة\nوأفكار أكثر إبداعًا';

  @override
  String get heroDescription => 'كل ما يحتاجه أصحاب الأفكار الإبداعية';

  @override
  String get shopNow => 'تسوّق الآن';

  @override
  String get exploreCreateHub => 'استكشف كريت هَب';

  @override
  String get artists => 'الفنانون';

  @override
  String get artistsSubtitle => 'مستلزمات ومعرض فني';

  @override
  String get diyMakers => 'الأعمال اليدوية والصنّاع';

  @override
  String get diyMakersSubtitle => 'أدوات ومجموعات';

  @override
  String get handmade => 'منتجات يدوية';

  @override
  String get handmadeSubtitle => 'هدايا ومنتجات للمنزل';

  @override
  String get popularCategories => 'التصنيفات الشائعة';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get paints => 'ألوان';

  @override
  String get brushes => 'فُرش';

  @override
  String get canvases => 'لوحات رسم';

  @override
  String get wood => 'خشب';

  @override
  String get plants => 'نباتات';

  @override
  String get featuredProducts => 'منتجات مميزة';

  @override
  String get catalogPlaceholder => 'ستظهر المنتجات هنا عند ربط كتالوج المتجر.';

  @override
  String get home => 'الرئيسية';

  @override
  String get search => 'بحث';

  @override
  String get cart => 'السلة';

  @override
  String get profile => 'حسابي';

  @override
  String get searchPlaceholderMessage =>
      'اعثر هنا على المنتجات الإبداعية والفنانين وأدوات الصنّاع.';

  @override
  String get cartPlaceholderMessage =>
      'ستظهر هنا المنتجات التي تضيفها إلى سلة التسوق.';

  @override
  String get profilePlaceholderMessage =>
      'ستظهر هنا تفاصيل حسابك وطلباتك والعناصر المحفوظة.';

  @override
  String get chatbotTitle => 'CreateHub AI';

  @override
  String get chatbotSubtitle => 'مساعدك للإبداع والطلبات';

  @override
  String get chatbotWelcome =>
      'أهلًا! هل تبحث عن مستلزمات الفن أو أدوات للمبتدئين أو هدية مصنوعة يدويًا في مصر؟ اسألني!';

  @override
  String get chatbotHint => 'اسأل عن المنتجات أو الهدايا أو الطلبات...';

  @override
  String get chatbotGiftSuggestion => 'أفكار هدايا بأقل من 500 جنيه';

  @override
  String get chatbotOrderSuggestion => 'تتبع آخر طلب';

  @override
  String get chatbotError => 'حدث خطأ، يرجى المحاولة مرة أخرى.';

  @override
  String get chatbotSend => 'إرسال الرسالة';

  @override
  String get chatbotTyping => 'المساعد يكتب';

  @override
  String get chatbotAddToCart => 'إضافة إلى السلة';

  @override
  String get chatbotOutOfStock => 'غير متوفر';

  @override
  String get chatbotArtSupplies => 'مستلزمات الفن';

  @override
  String get chatbotArtworks => 'أعمال فنية';

  @override
  String get chatbotDiyMakers => 'الأعمال اليدوية والمشاريع';

  @override
  String get chatbotHandmade => 'منتجات يدوية وهدايا';

  @override
  String chatbotPrice(String price) {
    return '$price ج.م.';
  }
}
