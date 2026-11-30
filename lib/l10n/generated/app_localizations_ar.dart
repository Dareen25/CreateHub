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
  String get favorites => 'المفضلة';

  @override
  String savedProducts(int count) {
    return '$count محفوظ';
  }

  @override
  String get allCategories => 'الكل';

  @override
  String get artSupplies => 'مستلزمات الفن';

  @override
  String get artworks => 'أعمال فنية';

  @override
  String get emptyFavorites => 'لا توجد منتجات محفوظة';

  @override
  String get emptyFavoritesCategory => 'لا توجد منتجات محفوظة في هذا القسم';

  @override
  String get moveToCart => 'نقل إلى السلة';

  @override
  String get outOfStock => 'غير متوفر';

  @override
  String productSeller(String name) {
    return 'بواسطة $name';
  }

  @override
  String productPrice(String price) {
    return '$price ج.م.';
  }
}
