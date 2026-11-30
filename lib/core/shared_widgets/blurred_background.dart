import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants/color_manager.dart';

class BlurredBackground extends StatelessWidget {
  const BlurredBackground({
    super.key,
    this.imagePath = 'assets/images/splash_background.jpeg',
    this.overlayColor = const Color(0xFF1A1A1A),
    this.overlayOpacity = 0.5,
    this.blurSigma = 0,
  });

  final String imagePath;
  final Color overlayColor;
  final double overlayOpacity;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (_, error, _) {
  debugPrint('BlurredBackground failed to load $imagePath: $error');
  return const ColoredBox(color: AppColors.backgroundDark);
},
    );

    if (blurSigma > 0) {
      image = Transform.scale(
        scale: 1.1,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: image,
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(child: image),
        Container(color: overlayColor.withValues(alpha: overlayOpacity)),
      ],
    );
  }
}