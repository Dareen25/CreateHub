import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../core/constants/font_manager.dart';
import '../../../../core/constants/style_manager.dart';
import '../../../../core/router/route_path.dart';
import '../../../../core/shared_widgets/blurred_background.dart';
import '../../../../l10n/generated/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _goNext();
      });

    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.35, curve: Curves.easeOut),
    );
    _scale = Tween<double>(begin: 0.85, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.35, curve: Curves.easeOutBack),
      ),
    );

    _controller.forward();
  }

  // Later: check onboarding/login state here before choosing the route.
  void _goNext() {
    if (!mounted) return;
    context.go(RoutePath.homeRoute);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const BlurredBackground(blurSigma: 14, overlayOpacity: 0.62),
          SafeArea(
            child: Stack(
              children: [
                PositionedDirectional(
                  top: 16,
                  end: 20,
                  child: _TagPill(label: l10n.splashTag),
                ),
                Center(
                  child: FadeTransition(
                    opacity: _fade,
                    child: ScaleTransition(
                      scale: _scale,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: AppColors.mint,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.white.withValues(alpha: 0.35),
                              ),
                            ),
                            child: const Icon(
                              Icons.palette_outlined,
                              size: 32,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.appTitle,
                            style: getBoldStyle(
                              fontFamily: FontConstants.balooThambi2,
                              color: AppColors.white,
                              fontSize: FontSize.s33,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.splashTagline,
                            style: getMediumStyle(
                              fontFamily: FontConstants.balooThambi2,
                              color: AppColors.peach,
                              fontSize: FontSize.s16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 110,
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (_, _) => ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: _controller.value,
                              minHeight: 5,
                              color: AppColors.mint,
                              backgroundColor:
                                  AppColors.white.withValues(alpha: 0.12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.splashConnecting,
                        style: getRegularStyle(
                          fontFamily: FontConstants.balooThambi2,
                          color: AppColors.white.withValues(alpha: 0.85),
                          fontSize: FontSize.s12,
                        ),
                      ),
                    ],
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

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: getRegularStyle(
        fontFamily: FontConstants.balooThambi2,
        color: AppColors.white.withValues(alpha: 0.9),
        fontSize: FontSize.s12,
      ),
    ),
  );
}