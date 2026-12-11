import 'package:createhub/features/discovery/presentation/widgets/section_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary_card.dart';
import '../widgets/promo_code_row.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final TextEditingController _promoController;

  @override
  void initState() {
    super.initState();
    final initialPromo = context.read<CartCubit>().state.appliedPromoCode ?? '';
    _promoController = TextEditingController(text: initialPromo);
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  Future<void> _confirmClearCart(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CartCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.clearCartConfirmTitle),
        content: Text(l10n.clearCartConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.terracotta),
            child: Text(l10n.clear),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      cubit.clearCart();
      _promoController.clear();
    }
  }

  void _showPromoFeedback(BuildContext context, CartState state) {
    if (state.promoStatus == PromoStatus.none) return;
    final l10n = AppLocalizations.of(context)!;

    final message = switch (state.promoStatus) {
      PromoStatus.applied => l10n.promoAppliedMessage(
        state.appliedPromoCode ?? '',
        state.discountPercent,
      ),
      PromoStatus.invalid => l10n.promoInvalidMessage,
      PromoStatus.cleared => l10n.promoClearedMessage,
      PromoStatus.none => '',
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.neutral50 : AppColors.primary;
    final chipBg = isDark ? AppColors.neutral800 : AppColors.cream;
    final chipText = isDark ? AppColors.neutral300 : AppColors.neutral700;
    final accentRed = isDark ? AppColors.peach : AppColors.terracotta;

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<CartCubit, CartState>(
          listenWhen: (previous, current) =>
              previous.promoStatus != current.promoStatus,
          listener: _showPromoFeedback,
          builder: (context, state) {
            final cubit = context.read<CartCubit>();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_rounded),
                            color: textColor,
                            onPressed: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(RoutePath.homeRoute);
                              }
                            },
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.myCart,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: textColor,
                                ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: chipBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              l10n.cartItemsCount(state.totalItemsCount),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: chipText,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      if (state.items.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => _confirmClearCart(context),
                          style: TextButton.styleFrom(
                            foregroundColor: accentRed,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                          ),
                          label: Text(
                            l10n.clearCart,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: state.items.isEmpty
                      ? const _EmptyCartView()
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          children: [
                            for (final item in state.items) ...[
                              CartItemCard(
                                item: item,
                                onIncrement: item.isAtStockLimit
                                    ? null
                                    : () => cubit.incrementQuantity(item.id),
                                onDecrement: () =>
                                    cubit.decrementQuantity(item.id),
                                onRemove: () => cubit.removeItem(item.id),
                              ),
                              const SizedBox(height: 12),
                            ],
                            const SizedBox(height: 4),
                            PromoCodeRow(
                              controller: _promoController,
                              onApply: () =>
                                  cubit.applyPromoCode(_promoController.text),
                            ),
                            const SizedBox(height: 16),
                            CartSummaryCard(state: state),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: FilledButton(
                                onPressed: () =>
                                    context.push(RoutePath.checkoutRoute),
                                style: FilledButton.styleFrom(
                                  backgroundColor: isDark
                                      ? AppColors.mint
                                      : AppColors.primary,
                                  foregroundColor: isDark
                                      ? AppColors.primary
                                      : AppColors.white,
                                  shape: const StadiumBorder(),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      l10n.checkout,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const SectionNavBar()

    );
  }
}

class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 64,
              color: AppColors.grey,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.emptyCartTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.neutral50 : AppColors.primary,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.cartPlaceholderMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey,
                  ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => context.go(RoutePath.homeRoute),
              child: Text(l10n.shopNow),
            ),
          ],
        ),
      ),
    );
  }
}
