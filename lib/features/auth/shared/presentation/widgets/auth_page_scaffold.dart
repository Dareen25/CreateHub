import 'package:flutter/material.dart';

import '../../../../../core/constants/color_manager.dart';

class AuthPageScaffold extends StatelessWidget {
  const AuthPageScaffold({
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.navigationTitle,
    this.onBack,
    this.showBrand = false,
    this.formSpacing = 24,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final String? navigationTitle;
  final VoidCallback? onBack;
  final bool showBrand;
  final double formSpacing;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, viewport) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (navigationTitle != null) ...[
                        _AuthNavigationBar(
                          title: navigationTitle!,
                          onBack: onBack,
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (showBrand) ...[
                        const _CreateHubBrand(),
                        const SizedBox(height: 20),
                      ],
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.black,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.neutral500),
                        ),
                      ],
                      SizedBox(height: formSpacing),
                      child,
                      if (footer != null) ...[
                        const SizedBox(height: 56),
                        footer!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _AuthNavigationBar extends StatelessWidget {
  const _AuthNavigationBar({required this.title, this.onBack});
  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: Row(
      children: [
        SizedBox.square(
          dimension: 40,
          child: IconButton(
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.white,
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 19),
          ),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox.square(dimension: 40),
      ],
    ),
  );
}

class _CreateHubBrand extends StatelessWidget {
  const _CreateHubBrand();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.hub_rounded, color: AppColors.white, size: 21),
      ),
      const SizedBox(width: 10),
      const Text(
        'CreateHub',
        style: TextStyle(
          color: AppColors.black,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}
