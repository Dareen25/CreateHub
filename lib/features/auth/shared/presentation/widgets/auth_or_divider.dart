import 'package:flutter/material.dart';

import '../../../../../core/constants/color_manager.dart';

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider(color: AppColors.cardBorder, height: 1)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.neutral500),
        ),
      ),
      const Expanded(child: Divider(color: AppColors.cardBorder, height: 1)),
    ],
  );
}
