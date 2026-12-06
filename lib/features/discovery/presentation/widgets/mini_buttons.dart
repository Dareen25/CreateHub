import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'section_style.dart';

/// Round icon button used in headers (back, cart, heart, bell…).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 38,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: cardColor(context),
      shape: CircleBorder(side: BorderSide(color: cardBorderColor(context))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * 0.5,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    ),
  );
}

/// Small heart on top of a card image.
// TODO(member 6): hook into the favorites feature and set [selected].
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({this.selected = false, this.onPressed, super.key});

  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: AppLocalizations.of(context)!.addToFavorites,
    child: Material(
      color: cardColor(context),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed ?? () {},
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(
            selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 16,
            color: selected
                ? Colors.red
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    ),
  );
}

/// Round "+" at the bottom-right of a card.
// TODO(member 4): hook into the cart (add product to cart).
class AddButton extends StatelessWidget {
  const AddButton({this.enabled = true, this.onPressed, super.key});

  final bool enabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = accentColor(context);
    return Tooltip(
      message: AppLocalizations.of(context)!.addToCartTooltip,
      child: Material(
        color: enabled ? color : color.withValues(alpha: 0.35),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? (onPressed ?? () {}) : null,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              Icons.add_rounded,
              size: 20,
              color: onAccentColor(context),
            ),
          ),
        ),
      ),
    );
  }
}
