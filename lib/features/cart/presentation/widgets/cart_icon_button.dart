
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../discovery/presentation/widgets/mini_buttons.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';

/// Cart icon with a badge showing how many items are in the cart.
class CartIconButton extends StatelessWidget {
  const CartIconButton({
    required this.onPressed,
    this.size = 38,
    super.key,
  });

  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocSelector<CartCubit, CartState, int>(
      selector: (state) => state.totalItemsCount,
      builder: (context, count) {
        return Badge(
          isLabelVisible: count > 0,
          label: Text(count > 99 ? '99+' : '$count'),
          offset: const Offset(-2, 2),
          child: CircleIconButton(
            icon: Icons.shopping_cart_outlined,
            tooltip: l10n.cart,
            onPressed: onPressed,
            size: size,
          ),
        );
      },
    );
  }
}
