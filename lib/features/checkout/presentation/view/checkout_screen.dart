import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../widgets/checkout_option_cards.dart';
import '../widgets/delivery_address_card.dart';

enum DeliveryMethod { standard, express }

enum PaymentMethod { cashOnDelivery, card, mobileWallet }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cityController = TextEditingController();
  final _streetController = TextEditingController();
  final _phoneController = TextEditingController();

  String _governorateKey = 'cairo';
  DeliveryMethod _deliveryMethod = DeliveryMethod.standard;
  PaymentMethod _paymentMethod = PaymentMethod.cashOnDelivery;

  @override
  void dispose() {
    _cityController.dispose();
    _streetController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  double get _deliveryFee =>
      _deliveryMethod == DeliveryMethod.standard ? 45 : 85;

  String _paymentLabel(AppLocalizations l10n) {
    return switch (_paymentMethod) {
      PaymentMethod.cashOnDelivery => l10n.cashOnDelivery,
      PaymentMethod.card => l10n.creditDebitCard,
      PaymentMethod.mobileWallet => l10n.mobileWallet,
    };
  }

  Future<void> _placeOrder(
    BuildContext context,
    String formattedTotal,
  ) async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CartCubit>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.orderPlacedTitle),
        content: Text(
          l10n.orderPlacedMessage(formattedTotal, _paymentLabel(l10n)),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );

    if (!context.mounted) return;
    cubit.clearCart();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.neutral50 : AppColors.primary;
    final cardBg = isDark ? AppColors.neutral900 : AppColors.white;
    final borderColor = isDark ? AppColors.neutral800 : AppColors.cardBorder;
    final priceFormat = NumberFormat('#,##0');

    final governorateMap = {
      'cairo': l10n.govCairo,
      'giza': l10n.govGiza,
      'alex': l10n.govAlexandria,
    };
    final selectedGovLabel = governorateMap[_governorateKey] ?? l10n.govCairo;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<CartCubit, CartState>(
          builder: (context, cartState) {
            final checkoutTotal =
                cartState.subtotal - cartState.discount + _deliveryFee;
            final formattedTotal =
                '${l10n.currencyEgp} ${priceFormat.format(checkoutTotal)}';

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => context.pop(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: cardBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: borderColor),
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            size: 20,
                            color: textColor,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          l10n.checkout,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                      children: [
                        DeliveryAddressCard(
                          selectedGovernorate: selectedGovLabel,
                          governorates: governorateMap.values.toList(),
                          onGovernorateChanged: (selectedLabel) {
                            final matchedEntry = governorateMap.entries
                                .firstWhere(
                                  (entry) => entry.value == selectedLabel,
                                  orElse: () => governorateMap.entries.first,
                                );
                            setState(() => _governorateKey = matchedEntry.key);
                          },
                          cityController: _cityController,
                          streetController: _streetController,
                          phoneController: _phoneController,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.deliveryMethod,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DeliveryOptionCard(
                                title: l10n.standardDelivery,
                                subtitle: l10n.standardDeliverySubtitle,
                                priceLabel: '${l10n.currencyEgp} 45',
                                isSelected:
                                    _deliveryMethod == DeliveryMethod.standard,
                                onTap: () => setState(
                                  () => _deliveryMethod =
                                      DeliveryMethod.standard,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DeliveryOptionCard(
                                title: l10n.expressDelivery,
                                subtitle: l10n.expressDeliverySubtitle,
                                priceLabel: '${l10n.currencyEgp} 85',
                                isSelected:
                                    _deliveryMethod == DeliveryMethod.express,
                                onTap: () => setState(
                                  () =>
                                      _deliveryMethod = DeliveryMethod.express,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.paymentMethod,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                        ),
                        const SizedBox(height: 10),
                        PaymentOptionCard(
                          icon: Icons.payments_outlined,
                          title: l10n.cashOnDelivery,
                          subtitle: l10n.cashOnDeliverySubtitle,
                          isSelected:
                              _paymentMethod == PaymentMethod.cashOnDelivery,
                          onTap: () => setState(
                            () =>
                                _paymentMethod = PaymentMethod.cashOnDelivery,
                          ),
                        ),
                        const SizedBox(height: 10),
                        PaymentOptionCard(
                          icon: Icons.credit_card_outlined,
                          title: l10n.creditDebitCard,
                          subtitle: l10n.creditDebitCardSubtitle,
                          isSelected: _paymentMethod == PaymentMethod.card,
                          onTap: () => setState(
                            () => _paymentMethod = PaymentMethod.card,
                          ),
                        ),
                        const SizedBox(height: 10),
                        PaymentOptionCard(
                          icon: Icons.account_balance_wallet_outlined,
                          title: l10n.mobileWallet,
                          subtitle: l10n.mobileWalletSubtitle,
                          isSelected:
                              _paymentMethod == PaymentMethod.mobileWallet,
                          onTap: () => setState(
                            () => _paymentMethod = PaymentMethod.mobileWallet,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: borderColor),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.orderTotalWithCount(
                                      cartState.totalItemsCount,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: AppColors.grey),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formattedTotal,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: textColor,
                                        ),
                                  ),
                                ],
                              ),
                              if (cartState.discount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.mint.withValues(alpha: 0.16)
                                        : AppColors.mint.withValues(
                                            alpha: 0.45,
                                          ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    l10n.promoAppliedBadge,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: isDark
                                              ? AppColors.mint
                                              : AppColors.primary,
                                        ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: () => _placeOrder(context, formattedTotal),
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            isDark ? AppColors.mint : AppColors.primary,
                        foregroundColor:
                            isDark ? AppColors.primary : AppColors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        l10n.placeOrderWithTotal(formattedTotal),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
