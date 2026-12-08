import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _duration = Duration(milliseconds: 350);
  static const _curve = Curves.easeOutCubic;
  static const _pageCount = 2;

  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pageCount - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

Future<void> _finish() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('onboarding_seen', true);
  if (!mounted) return;
  context.go(RoutePath.homeRoute);
}

  void _next() => _isLast
      ? _finish()
      : _controller.nextPage(duration: _duration, curve: _curve);

  void _back() => _controller.previousPage(duration: _duration, curve: _curve);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onPrimary = isDark ? AppColors.primary : AppColors.white;

    final pages = [
      OnboardingPageData(
        image: 'assets/images/onboarding_1.jpeg',
        lightFrame: AppColors.lavender,
        darkFrame: const Color(0xFF3A3A3F),
        title: l10n.onboarding1Title,
        description: l10n.onboarding1Description,
      ),
      OnboardingPageData(
        image: 'assets/images/onboarding_2.jpeg',
        lightFrame: AppColors.peach,
        darkFrame: const Color(0xFF4A3F3D),
        title: l10n.onboarding2Title,
        description: l10n.onboarding2Description,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _index == 0
                          ? Row(
                              key: const ValueKey('logo'),
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: colors.primary,
                                  foregroundColor: onPrimary,
                                  child: const Icon(
                                    Icons.palette_outlined,
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  l10n.appTitle,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            )
                          : IconButton(
                              key: const ValueKey('back'),
                              onPressed: _back,
                              style: IconButton.styleFrom(
                                side: BorderSide(color: colors.outlineVariant),
                              ),
                              icon: const Icon(Icons.arrow_back, size: 18),
                            ),
                    ),
                    TextButton(
                      onPressed: _finish,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.onSurfaceVariant,
                      ),
                      child: Text(l10n.skip),
                    ),
                  ],
                ),
              ),
            ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => OnboardingPage(data: pages[i]),
              ),
            ),

            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pageCount,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 24 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? colors.primary
                        : colors.onSurface.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: onPrimary,
                    shape: const StadiumBorder(),
                  ),
                  child: _isLast
                      ? Text(l10n.getStarted)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.next),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}