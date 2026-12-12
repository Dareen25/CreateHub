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
import '../../../discovery/presentation/widgets/section_style.dart';
import '../../../favorites/presentation/cubit/favorites_cubit.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/data/repos/order_repo.dart';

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
      body: StreamBuilder<User?>(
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

                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: _ProfileMintHeader(
                          user: user,
                          orders: orders,
                          favoritesCount: favoritesCount,
                          cartCount: cartCount,
                          l10n: l10n,
                          isAr: isAr,
                          onBack: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(RoutePath.homeRoute);
                            }
                          },
                          onCart: () => context.push(RoutePath.cartRoute),
                          onPrimaryAction: () {
                            if (user == null) {
                              context.push(RoutePath.loginRoute);
                            } else if (orders.isNotEmpty) {
                              context.push(
                                RoutePath.orderTrackingRoute,
                                extra: orders.first.id,
                              );
                            } else {
                              context.go(RoutePath.homeRoute);
                            }
                          },
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            _QuickActionsGrid(
                              isSignedIn: user != null,
                              ordersCount: orders.length,
                              favoritesCount: favoritesCount ?? 0,
                              cartCount: cartCount,
                              l10n: l10n,
                              isAr: isAr,
                              onOrdersTap: () => _handleOrdersTap(
                                context,
                                user: user,
                                orders: orders,
                                isAr: isAr,
                              ),
                              onFavoritesTap: () {
                                if (user == null) {
                                  context.push(RoutePath.loginRoute);
                                } else {
                                  context.push(RoutePath.favoritesRoute);
                                }
                              },
                              onCartTap: () =>
                                  context.push(RoutePath.cartRoute),
                              onAssistantTap: () =>
                                  context.push(RoutePath.chatbotRoute),
                            ),
                            const SizedBox(height: 24),
                            if (user == null)
                              _GuestAuthCard(
                                l10n: l10n,
                                isAr: isAr,
                                onSignIn: () =>
                                    context.push(RoutePath.loginRoute),
                                onRegister: () =>
                                    context.push(RoutePath.registerRoute),
                              )
                            else ...[
                              _OrdersSectionHeader(
                                count: orders.length,
                                isAr: isAr,
                                onSeeAll: orders.isEmpty
                                    ? null
                                    : () => _showOrdersSheet(
                                        context,
                                        orders: orders,
                                        isAr: isAr,
                                      ),
                              ),
                              const SizedBox(height: 12),
                              if (ordersSnapshot.connectionState ==
                                      ConnectionState.waiting &&
                                  orders.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 24),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              else if (orders.isEmpty)
                                _EmptyOrdersCard(
                                  isAr: isAr,
                                  onShopNow: () =>
                                      context.go(RoutePath.homeRoute),
                                )
                              else
                                ...orders
                                    .take(3)
                                    .map(
                                      (order) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: _OrderPreviewCard(
                                          order: order,
                                          isAr: isAr,
                                          onTap: () => context.push(
                                            RoutePath.orderTrackingRoute,
                                            extra: order.id,
                                          ),
                                        ),
                                      ),
                                    ),
                              const SizedBox(height: 16),
                              _SignOutButton(
                                isAr: isAr,
                                onPressed: () async {
                                  await FirebaseAuth.instance.signOut();
                                },
                              ),
                            ],
                          ]),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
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

  void _showOrdersSheet(
    BuildContext context, {
    required List<OrderModel> orders,
    required bool isAr,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode(context)
          ? AppColors.neutral900
          : AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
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
                    return _OrderPreviewCard(
                      order: order,
                      isAr: isAr,
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        context.push(
                          RoutePath.orderTrackingRoute,
                          extra: order.id,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileMintHeader extends StatelessWidget {
  const _ProfileMintHeader({
    required this.user,
    required this.orders,
    required this.favoritesCount,
    required this.cartCount,
    required this.l10n,
    required this.isAr,
    required this.onBack,
    required this.onCart,
    required this.onPrimaryAction,
  });

  final User? user;
  final List<OrderModel> orders;
  final int? favoritesCount;
  final int cartCount;
  final AppLocalizations l10n;
  final bool isAr;
  final VoidCallback onBack;
  final VoidCallback onCart;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode(context);
    final headerBg = isDark
        ? Color.lerp(AppColors.mint, AppColors.backgroundDark, 0.72)!
        : AppColors.mint;
    final textColor = isDark ? AppColors.neutral50 : AppColors.primary;
    final subtextColor = isDark
        ? AppColors.neutral200
        : AppColors.primary.withValues(alpha: 0.75);

    final displayName = _resolveDisplayName(user, isAr);
    final emailText = user?.email ?? (isAr ? 'حساب زائر' : 'Guest account');

    return Container(
      decoration: BoxDecoration(
        color: headerBg,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _CircleHeaderButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: onBack,
                  ),
                  Badge(
                    isLabelVisible: cartCount > 0,
                    label: Text(cartCount > 99 ? '99+' : '$cartCount'),
                    offset: const Offset(-2, 2),
                    child: _CircleHeaderButton(
                      icon: Icons.shopping_cart_outlined,
                      tooltip: l10n.cart,
                      onPressed: onCart,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? AppColors.neutral800
                          : AppColors.white.withValues(alpha: 0.35),
                      border: Border.all(
                        color: isDark ? AppColors.neutral700 : AppColors.white,
                        width: 2.5,
                      ),
                    ),
                    child: ClipOval(
                      child:
                          user?.photoURL != null && user!.photoURL!.isNotEmpty
                          ? Image.network(
                              user!.photoURL!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _AvatarInitials(
                                name: displayName,
                                color: textColor,
                              ),
                            )
                          : _AvatarInitials(
                              name: displayName,
                              color: textColor,
                            ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: textColor,
                                    ),
                              ),
                            ),
                            if (user != null) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.verified_rounded,
                                size: 18,
                                color: isDark
                                    ? AppColors.mint
                                    : AppColors.slateBlue,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.mail_outline_rounded,
                              size: 14,
                              color: subtextColor,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                emailText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: subtextColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          user == null
                              ? (isAr
                                    ? 'سجل دخولك لمتابعة الطلبات والمفضلة'
                                    : 'Sign in to track orders & favorites')
                              : (isAr
                                    ? '${orders.length} طلبات  •  ${favoritesCount ?? 0} مفضلة  •  $cartCount في السلة'
                                    : '${orders.length} orders  •  ${favoritesCount ?? 0} saved  •  $cartCount in cart'),
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: textColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: onPrimaryAction,
                  style: FilledButton.styleFrom(
                    backgroundColor: accentColor(context),
                    foregroundColor: onAccentColor(context),
                    shape: const StadiumBorder(),
                  ),
                  icon: Icon(
                    user == null
                        ? Icons.login_rounded
                        : (orders.isNotEmpty
                              ? Icons.local_shipping_outlined
                              : Icons.explore_outlined),
                    size: 20,
                  ),
                  label: Text(
                    user == null
                        ? l10n.loginAction
                        : (orders.isNotEmpty
                              ? (isAr ? 'تتبع أحدث طلب' : 'Track Latest Order')
                              : l10n.exploreCreateHub),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _resolveDisplayName(User? user, bool isAr) {
    if (user == null) {
      return isAr ? 'أهلاً بك في كريت هاب' : 'Welcome to CreateHub';
    }
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = user.email?.trim() ?? '';
    if (email.contains('@')) return email.split('@').first;
    return isAr ? 'مستخدم كريت هاب' : 'CreateHub Member';
  }
}

class _AvatarInitials extends StatelessWidget {
  const _AvatarInitials({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isNotEmpty ? trimmed[0].toUpperCase() : 'C';
    return Center(
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _CircleHeaderButton extends StatelessWidget {
  const _CircleHeaderButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode(context);
    return Material(
      color: isDark ? AppColors.neutral800 : AppColors.white,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: isDark ? AppColors.neutral50 : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.isSignedIn,
    required this.ordersCount,
    required this.favoritesCount,
    required this.cartCount,
    required this.l10n,
    required this.isAr,
    required this.onOrdersTap,
    required this.onFavoritesTap,
    required this.onCartTap,
    required this.onAssistantTap,
  });

  final bool isSignedIn;
  final int ordersCount;
  final int favoritesCount;
  final int cartCount;
  final AppLocalizations l10n;
  final bool isAr;
  final VoidCallback onOrdersTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onCartTap;
  final VoidCallback onAssistantTap;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.48,
      children: [
        _ActionCard(
          title: isAr ? 'طلباتي' : 'My Orders',
          subtitle: isSignedIn
              ? (isAr ? '$ordersCount طلب' : '$ordersCount orders')
              : (isAr ? 'سجل للمتابعة' : 'Sign in to view'),
          icon: Icons.inventory_2_outlined,
          pillColor: AppColors.mint,
          pillText: isAr ? 'الطلبات' : 'Orders',
          onTap: onOrdersTap,
        ),
        _ActionCard(
          title: l10n.favorites,
          subtitle: isSignedIn
              ? l10n.savedProducts(favoritesCount)
              : (isAr ? 'سجل للعرض' : 'Sign in to view'),
          icon: Icons.favorite_border_rounded,
          pillColor: AppColors.peach,
          pillText: isAr ? 'المفضلة' : 'Saved',
          onTap: onFavoritesTap,
        ),
        _ActionCard(
          title: l10n.myCart,
          subtitle: l10n.cartItemsCount(cartCount),
          icon: Icons.shopping_cart_outlined,
          pillColor: AppColors.lavender,
          pillText: l10n.cart,
          onTap: onCartTap,
        ),
        _ActionCard(
          title: l10n.aiAssistant,
          subtitle: isAr ? 'اقتراحات الهدايا' : 'Gift & art helper',
          icon: Icons.smart_toy_outlined,
          pillColor: AppColors.yellow,
          pillText: 'AI',
          onTap: onAssistantTap,
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.pillColor,
    required this.pillText,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color pillColor;
  final String pillText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode(context);
    final pillBg = isDark
        ? Color.lerp(pillColor, AppColors.backgroundDark, 0.55)!
        : pillColor.withValues(alpha: 0.45);

    return Material(
      color: cardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cardBorderColor(context)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.neutral800 : AppColors.cream,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: isDark ? AppColors.neutral50 : AppColors.primary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      pillText,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.neutral50 : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestAuthCard extends StatelessWidget {
  const _GuestAuthCard({
    required this.l10n,
    required this.isAr,
    required this.onSignIn,
    required this.onRegister,
  });

  final AppLocalizations l10n;
  final bool isAr;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.profilePlaceholderMessage,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.grey),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: onSignIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: accentColor(context),
                    foregroundColor: onAccentColor(context),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(l10n.loginAction),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onRegister,
                  style: OutlinedButton.styleFrom(
                    shape: const StadiumBorder(),
                    side: BorderSide(color: cardBorderColor(context)),
                  ),
                  child: Text(
                    l10n.registerAction,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrdersSectionHeader extends StatelessWidget {
  const _OrdersSectionHeader({
    required this.count,
    required this.isAr,
    this.onSeeAll,
  });

  final int count;
  final bool isAr;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          isAr ? 'أحدث الطلبات' : 'Recent Orders',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: Text(isAr ? 'عرض الكل ($count)' : 'See all ($count)'),
          ),
      ],
    );
  }
}

class _OrderPreviewCard extends StatelessWidget {
  const _OrderPreviewCard({
    required this.order,
    required this.isAr,
    required this.onTap,
  });

  final OrderModel order;
  final bool isAr;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode(context);
    final fmt = NumberFormat('#,##0', 'en_US');
    final dateStr = DateFormat('MMM d, yyyy').format(order.createdAt);

    return Material(
      color: cardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: cardBorderColor(context)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.neutral800 : AppColors.cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.local_shipping_outlined,
                  color: isDark ? AppColors.neutral50 : AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          order.orderNumber,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(order.status)
                                .withValues(alpha: isDark ? 0.35 : 0.45),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _statusLabel(order.status, isAr),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$dateStr  •  EGP ${fmt.format(order.totalAmount)}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'delivered' => AppColors.mint,
      'out_for_delivery' => AppColors.lavender,
      'crafting' => AppColors.yellow,
      _ => AppColors.peach,
    };
  }

  String _statusLabel(String status, bool isAr) {
    if (!isAr) {
      return switch (status) {
        'placed' => 'Placed',
        'confirmed' => 'Confirmed',
        'crafting' => 'Crafting',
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
}

class _EmptyOrdersCard extends StatelessWidget {
  const _EmptyOrdersCard({required this.isAr, required this.onShopNow});

  final bool isAr;
  final VoidCallback onShopNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cardBorderColor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDarkMode(context)
                  ? AppColors.neutral800
                  : AppColors.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shopping_bag_outlined, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isAr ? 'مفيش طلبات لسه — ابدأ تسوق وهتلاقي طلباتك هنا.' : 'No orders yet — start exploring and your orders will appear here.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: AppColors.grey),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: onShopNow, child: Text(isAr ? 'تسوق' : 'Shop')),
        ],
      ),
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.isAr, required this.onPressed});

  final bool isAr;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.coral,
        side: BorderSide(color: AppColors.coral.withValues(alpha: 0.45)),
        shape: const StadiumBorder(),
        minimumSize: const Size.fromHeight(48),
      ),
      icon: const Icon(Icons.logout_rounded, size: 18),
      label: Text(isAr ? 'تسجيل الخروج' : 'Sign out'),
    );
  }
}
