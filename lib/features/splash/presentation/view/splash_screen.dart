import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../core/constants/font_manager.dart';
import '../../../../core/router/route_path.dart';
import '../../../../core/shared_widgets/blurred_background.dart';
import '../../../../l10n/generated/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('onboarding_seen') ?? false;
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    context.go(seen ? RoutePath.homeRoute : RoutePath.onBoardingRoute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const BlurredBackground(blurSigma: 8, overlayOpacity: 0.55),
          SafeArea(
            child: Stack(
              fit: StackFit.expand,
              children: [
                PositionedDirectional(
                  top: 16,
                  end: 20,
                  child: _MarketplacePill(label: l10n.splashMarketplace),
                ),
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOut,
                    builder: (context, value, child) =>
                        Opacity(opacity: value, child: child),
                    child: _Brand(
                      title: l10n.appTitle,
                      tagline: l10n.splashTagline,
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 28,
                  child: Text(
                    l10n.splashFooter,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: FontConstants.balooThambi2,
                      fontSize: FontSize.s14,
                      color: AppColors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.title, required this.tagline});

  final String title;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.35),
            ),
          ),
          child: const Icon(
            Icons.palette_outlined,
            size: 40,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: const TextStyle(
            fontFamily: FontConstants.balooThambi2,
            fontSize: FontSize.s35,
            fontWeight: FontWeightManager.bold,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          tagline,
          style: const TextStyle(
            fontFamily: FontConstants.balooThambi2,
            fontSize: FontSize.s17,
            fontWeight: FontWeightManager.medium,
            color: AppColors.peach,
          ),
        ),
      ],
    );
  }
}

class _MarketplacePill extends StatelessWidget {
  const _MarketplacePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.12)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: FontConstants.balooThambi2,
          fontSize: FontSize.s14,
          color: AppColors.white.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}