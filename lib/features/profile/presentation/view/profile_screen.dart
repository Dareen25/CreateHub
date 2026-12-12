import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../../discovery/presentation/widgets/section_nav_bar.dart';
import '../../../discovery/presentation/widgets/section_style.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/data/repos/order_repo.dart';
import '../app_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final OrderRepo _orderRepo = OrderRepo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      bottomNavigationBar: const SectionNavBar(),
      floatingActionButton: FloatingActionButton(
        heroTag: 'profile_chatbot_fab',
        onPressed: () => context.push(RoutePath.chatbotRoute),
        tooltip: l10n.aiAssistant,
        backgroundColor: accentColor(context),
        foregroundColor: onAccentColor(context),
        shape: const CircleBorder(),
        child: const Icon(Icons.smart_toy_outlined, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        bottom: false,
        child: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, authSnapshot) {
            final user = authSnapshot.data;

            return StreamBuilder<List<OrderModel>>(
              stream: user == null
                  ? Stream.value(const [])
                  : _orderRepo.watchUserOrders(user.uid),
              builder: (context, ordersSnapshot) {
                final orders = ordersSnapshot.data ?? const <OrderModel>[];

                return BlocSelector<CartCubit, CartState, int>(
                  selector: (state) => state.totalItemsCount,
                  builder: (context, cartCount) {
                    int? favoritesCount;
                    if (user != null) {
                      try {
                        favoritesCount = context
                            .watch<FavoritesCubit>()
                            .state
                            .data
                            ?.length;
                      } catch (_) {
                        favoritesCount = null;
                      }
                    }

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                      children: [
                        _TopBar(
                          cartCount: cartCount,
                          cartTooltip: l10n.cart,
                          onBack: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(RoutePath.homeRoute);
                            }
                          },
                          onCart: () => context.push(RoutePath.cartRoute),
                        ),
                        const SizedBox(height: 20),
                        _UserHeaderRow(
                          user: user,
                          isAr: isAr,
                          actionLabel: user == null
                              ? l10n.loginAction
                              : (isAr ? 'تعديل الحساب' : 'Edit Profile'),
                          onAction: () {
                            if (user == null) {
                              context.push(RoutePath.loginRoute);
                            } else {
                              _showEditProfileDialog(context, user, isAr);
                            }
                          },
                        ),
                        const SizedBox(height: 22),
                        _GroupedMenuCard(
                          items: [
                            _ProfileMenuItem(
                              icon: Icons.local_shipping_outlined,
                              iconBg: AppColors.peach.withValues(alpha: 0.25),
                              iconColor: AppColors.terracotta,
                              title: isAr ? 'طلباتي' : 'My Orders',
                              subtitle: _ordersSubtitle(
                                user: user,
                                orders: orders,
                                isAr: isAr,
                              ),
                              onTap: () => _handleOrdersTap(
                                context,
                                user: user,
                                orders: orders,
                                isAr: isAr,
                              ),
                            ),
                            _ProfileMenuItem(
                              icon: Icons.favorite_border_rounded,
                              iconBg: AppColors.peach.withValues(alpha: 0.3),
                              iconColor: AppColors.coral,
                              title: l10n.favorites,
                              subtitle: user == null
                                  ? (isAr
                                        ? 'سجل لعرض المفضلة'
                                        : 'Sign in to view saved items')
                                  : (isAr
                                        ? '${favoritesCount ?? 0} عنصر محفوظ'
                                        : '${favoritesCount ?? 0} saved items'),
                              onTap: () {
                                if (user == null) {
                                  context.push(RoutePath.loginRoute);
                                } else {
                                  context.push(RoutePath.favoritesRoute);
                                }
                              },
                            ),
                            _ProfileMenuItem(
                              icon: Icons.storefront_outlined,
                              iconBg: AppColors.lavender.withValues(
                                alpha: 0.35,
                              ),
                              iconColor: AppColors.slateBlue,
                              title: isAr
                                  ? 'أعمالي ولوحة البائع'
                                  : 'My Artwork & Seller Studio',
                              subtitle: isAr
                                  ? 'لوحة تحكم الفنان والبائع'
                                  : 'Artist-Seller Dashboard',
                              onTap: () =>
                                  _showSellerStudioSheet(context, isAr),
                            ),
                            _ProfileMenuItem(
                              icon: Icons.help_outline_rounded,
                              iconBg: AppColors.cream,
                              iconColor: AppColors.primary,
                              title: isAr
                                  ? 'المساعدة والأسئلة الشائعة'
                                  : 'Help & FAQ',
                              onTap: () => _showHelpFaqSheet(context, isAr),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _AppPreferencesCard(isAr: isAr),
                        const SizedBox(height: 18),
                        if (user == null)
                          _GuestSignInCard(
                            l10n: l10n,
                            onSignIn: () => context.push(RoutePath.loginRoute),
                            onRegister: () =>
                                context.push(RoutePath.registerRoute),
                          )
                        else
                          _LogOutButton(
                            label: isAr ? 'تسجيل الخروج' : 'Log Out',
                            onPressed: () async {
                              await FirebaseAuth.instance.signOut();
                            },
                          ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  String _ordersSubtitle({
    required User? user,
    required List<OrderModel> orders,
    required bool isAr,
  }) {
    if (user == null) {
      return isAr ? 'سجل لمتابعة طلباتك' : 'Sign in to view orders';
    }
    if (orders.isEmpty) {
      return isAr ? 'لا توجد طلبات حتى الآن' : 'No orders yet';
    }
    final latest = orders.first;
    final statusText = _statusLabel(latest.status, isAr);
    return '${latest.orderNumber} · $statusText';
  }

  String _statusLabel(String status, bool isAr) {
    if (!isAr) {
      return switch (status) {
        'placed' => 'Placed',
        'confirmed' => 'Confirmed',
        'crafting' => 'Preparing',
        'out_for_delivery' => 'On the Way',
        'delivered' => 'Delivered',
        _ => 'Processing',
      };
    }
    return switch (status) {
      'placed' => 'تم الطلب',
      'confirmed' => 'تم التأكيد',
      'crafting' => 'قيد التجهيز',
      'out_for_delivery' => 'في الطريق',
      'delivered' => 'تم التوصيل',
      _ => 'قيد المعالجة',
    };
  }

  void _handleOrdersTap(
    BuildContext context, {
    required User? user,
    required List<OrderModel> orders,
    required bool isAr,
  }) {
    if (user == null) {
      context.push(RoutePath.loginRoute);
      return;
    }
    if (orders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAr ? 'لا توجد طلبات حتى الآن' : 'You have no orders yet.',
          ),
        ),
      );
      return;
    }
    if (orders.length == 1) {
      context.push(RoutePath.orderTrackingRoute, extra: orders.first.id);
      return;
    }
    _showOrdersSheet(context, orders: orders, isAr: isAr);
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    User user,
    bool isAr,
  ) async {
    final controller = TextEditingController(text: user.displayName ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isAr ? 'تعديل الاسم' : 'Edit Profile'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: isAr ? 'الاسم المعروض' : 'Display name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(isAr ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(isAr ? 'حفظ' : 'Save'),
          ),
        ],
      ),
    );
    if (saved == true) {
      final newName = controller.text.trim();
      if (newName.isNotEmpty) {
        await user.updateDisplayName(newName);
        await user.reload();
        if (mounted) setState(() {});
      }
    }
    controller.dispose();
  }

  void _showOrdersSheet(
    BuildContext context, {
    required List<OrderModel> orders,
    required bool isAr,
  }) {
    final fmt = NumberFormat('#,##0', 'en_US');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode(context)
          ? AppColors.neutral900
          : AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutral300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                children: [
                  Text(
                    isAr ? 'طلباتي' : 'My Orders',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    '${orders.length}',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: AppColors.grey),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: orders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  final order = orders[index];
                  final dateStr = DateFormat('MMM d, yyyy')
                      .format(order.createdAt);
                  return Material(
                    color: cardColor(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: cardBorderColor(context)),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        context.push(
                          RoutePath.orderTrackingRoute,
                          extra: order.id,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: isDarkMode(context)
                                    ? AppColors.neutral800
                                    : AppColors.cream,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.local_shipping_outlined,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${order.orderNumber} · ${_statusLabel(order.status, isAr)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$dateStr  •  EGP ${fmt.format(order.totalAmount)}',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: AppColors.grey),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSellerStudioSheet(BuildContext context, bool isAr) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDarkMode(context)
          ? AppColors.neutral900
          : AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isAr ? 'أعمالي ولوحة البائع' : 'My Artwork & Seller Studio',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              isAr
                  ? 'لوحة تحكم الفنانين والبائعين قريباً — يمكنك الآن تصفح معرض الفنانين واستكشاف الأعمال.'
                  : 'The Artist-Seller Dashboard is coming soon. Meanwhile, explore the Artists Gallery!',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.grey),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                Navigator.of(sheetContext).pop();
                context.go(RoutePath.section('artists'));
              },
              style: FilledButton.styleFrom(
                backgroundColor: accentColor(context),
                foregroundColor: onAccentColor(context),
                shape: const StadiumBorder(),
              ),
              child: Text(isAr ? 'تصفح معرض الفنانين' : 'Open Artists Gallery'),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpFaqSheet(BuildContext context, bool isAr) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDarkMode(context)
          ? AppColors.neutral900
          : AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isAr ? 'المساعدة والأسئلة الشائعة' : 'Help & FAQ',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              isAr
                  ? '• التوصيل داخل القاهرة والجيزة خلال 2–3 أيام عمل.\n• الدفع متاح عند الاستلام أو بالبطاقة أو المحفظة الإلكترونية.\n• لمتابعة طلبك اضغط على "طلباتي" في البروفايل.'
                  : '• Delivery across Cairo & Giza takes 2–3 business days.\n• Cash on Delivery, Cards, and Mobile Wallets are supported.\n• Track live status anytime from My Orders.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.grey, height: 1.5),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(sheetContext).pop();
                context.push(RoutePath.chatbotRoute);
              },
              style: FilledButton.styleFrom(
                backgroundColor: accentColor(context),
                foregroundColor: onAccentColor(context),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.smart_toy_outlined, size: 18),
              label: Text(isAr ? 'اسأل المساعد الذكي' : 'Ask CreateHub AI'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.cartCount,
    required this.cartTooltip,
    required this.onBack,
    required this.onCart,
  });

  final int cartCount;
  final String cartTooltip;
  final VoidCallback onBack;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _CircleOutlineButton(
          icon: Icons.arrow_back_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
        ),
        Badge(
          isLabelVisible: cartCount > 0,
          backgroundColor: AppColors.coral,
          textColor: AppColors.white,
          label: Text(cartCount > 99 ? '99+' : '$cartCount'),
          offset: const Offset(-2, 2),
          child: _CircleOutlineButton(
            icon: Icons.shopping_cart_outlined,
            tooltip: cartTooltip,
            onPressed: onCart,
          ),
        ),
      ],
    );
  }
}

class _CircleOutlineButton extends StatelessWidget {
  const _CircleOutlineButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: cardColor(context),
      shape: CircleBorder(side: BorderSide(color: cardBorderColor(context))),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icon,
              size: 20,
              color: isDarkMode(context)
                  ? AppColors.neutral50
                  : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _UserHeaderRow extends StatelessWidget {
  const _UserHeaderRow({
    required this.user,
    required this.isAr,
    required this.actionLabel,
    required this.onAction,
  });

  final User? user;
  final bool isAr;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode(context);
    final displayName = _resolveName(user, isAr);
    final emailText =
        user?.email ?? (isAr ? 'تصفح كزائر' : 'Sign in to sync your account');

    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? AppColors.neutral800 : AppColors.cream,
            border: Border.all(color: cardBorderColor(context)),
          ),
          child: ClipOval(
            child: user?.photoURL != null && user!.photoURL!.isNotEmpty
                ? Image.network(
                    user!.photoURL!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _InitialsAvatar(displayName),
                  )
                : _InitialsAvatar(displayName),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                emailText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.grey),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        OutlinedButton(
          onPressed: onAction,
          style: OutlinedButton.styleFrom(
            backgroundColor: cardColor(context),
            foregroundColor: isDark ? AppColors.neutral50 : AppColors.primary,
            side: BorderSide(color: cardBorderColor(context)),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            actionLabel,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  String _resolveName(User? user, bool isAr) {
    if (user == null) return isAr ? 'زائر كريت هاب' : 'CreateHub Guest';
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = user.email?.trim() ?? '';
    if (email.contains('@')) return email.split('@').first;
    return isAr ? 'مستخدم كريت هاب' : 'CreateHub Member';
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final letter = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : 'C';
    return Center(
      child: Text(
        letter,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.grey),
      ),
    );
  }
}

class _ProfileMenuItem {
  const _ProfileMenuItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
}

class _GroupedMenuCard extends StatelessWidget {
  const _GroupedMenuCard({required this.items});

  final List<_ProfileMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode(context);

    return Container(
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cardBorderColor(context)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            InkWell(
              onTap: items[i].onTap,
              borderRadius: BorderRadius.vertical(
                top: i == 0 ? const Radius.circular(22) : Radius.zero,
                bottom: i == items.length - 1
                    ? const Radius.circular(22)
                    : Radius.zero,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? AppColors.neutral800 : items[i].iconBg,
                      ),
                      child: Icon(
                        items[i].icon,
                        size: 19,
                        color: isDark
                            ? AppColors.neutral50
                            : items[i].iconColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].title,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (items[i].subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              items[i].subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.grey),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.grey,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            if (i < items.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: cardBorderColor(context),
              ),
          ],
        ],
      ),
    );
  }
}

class _AppPreferencesCard extends StatelessWidget {
  const _AppPreferencesCard({required this.isAr});

  final bool isAr;

  @override
  Widget build(BuildContext context) {
    final prefs = AppPreferences.instance;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAr ? 'تفضيلات التطبيق' : 'App Preferences',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Text(
            isAr ? 'المظهر' : 'Theme',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.grey),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: prefs.themeMode,
            builder: (context, currentMode, _) {
              return _SegmentedPillBar<ThemeMode>(
                selected: currentMode,
                onSelected: prefs.setThemeMode,
                options: [
                  _SegmentOption(
                    value: ThemeMode.light,
                    label: isAr ? 'فاتح' : 'Light',
                  ),
                  _SegmentOption(
                    value: ThemeMode.dark,
                    label: isAr ? 'داكن' : 'Dark',
                  ),
                  _SegmentOption(
                    value: ThemeMode.system,
                    label: isAr ? 'النظام' : 'System',
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            isAr ? 'اللغة' : 'Language',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.grey),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<Locale?>(
            valueListenable: prefs.locale,
            builder: (context, currentLocale, _) {
              final activeCode =
                  currentLocale?.languageCode ??
                  Localizations.localeOf(context).languageCode;
              return _SegmentedPillBar<String>(
                selected: activeCode == 'ar' ? 'ar' : 'en',
                onSelected: (code) => prefs.setLocale(Locale(code)),
                options: const [
                  _SegmentOption(value: 'en', label: 'English (LTR)'),
                  _SegmentOption(value: 'ar', label: 'العربية (RTL)'),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SegmentOption<T> {
  const _SegmentOption({required this.value, required this.label});

  final T value;
  final String label;
}

class _SegmentedPillBar<T> extends StatelessWidget {
  const _SegmentedPillBar({
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final T selected;
  final List<_SegmentOption<T>> options;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.neutral800 : AppColors.cream,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = option.value == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(option.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: isSelected ? accentColor(context) : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? onAccentColor(context)
                        : (isDark
                              ? AppColors.neutral300
                              : AppColors.neutral700),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _LogOutButton extends StatelessWidget {
  const _LogOutButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: cardColor(context),
        foregroundColor: AppColors.coral,
        side: BorderSide(color: cardBorderColor(context)),
        shape: const StadiumBorder(),
        minimumSize: const Size.fromHeight(48),
      ),
      icon: const Icon(Icons.logout_rounded, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _GuestSignInCard extends StatelessWidget {
  const _GuestSignInCard({
    required this.l10n,
    required this.onSignIn,
    required this.onRegister,
  });

  final AppLocalizations l10n;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton(
            onPressed: onSignIn,
            style: FilledButton.styleFrom(
              backgroundColor: accentColor(context),
              foregroundColor: onAccentColor(context),
              shape: const StadiumBorder(),
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(l10n.loginAction),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton(
            onPressed: onRegister,
            style: OutlinedButton.styleFrom(
              backgroundColor: cardColor(context),
              side: BorderSide(color: cardBorderColor(context)),
              shape: const StadiumBorder(),
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(
              l10n.registerAction,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}
