import 'package:flutter/material.dart';

import '../../../../core/constants/color_manager.dart';

/// Network image that degrades to a soft placeholder when the URL is empty
/// (the seed data has `imageUrl: ""`), still loading, or broken.
class CatalogImage extends StatelessWidget {
  const CatalogImage({
    required this.url,
    this.icon = Icons.palette_outlined,
    super.key,
  });

  final String? url;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Center(child: Icon(icon, size: 36, color: AppColors.brown)),
    );
    final source = url;
    if (source == null || source.isEmpty) return placeholder;
    return Image.network(
      source,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => placeholder,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder,
    );
  }
}
