import 'package:flutter/material.dart';

import '../../../../core/constants/color_manager.dart';
import '../../../../l10n/generated/app_localizations.dart';

class DeliveryAddressCard extends StatelessWidget {
  const DeliveryAddressCard({
    required this.selectedGovernorate,
    required this.governorates,
    required this.onGovernorateChanged,
    required this.cityController,
    required this.streetController,
    required this.phoneController,
    super.key,
  });

  final String selectedGovernorate;
  final List<String> governorates;
  final ValueChanged<String?> onGovernorateChanged;
  final TextEditingController cityController;
  final TextEditingController streetController;
  final TextEditingController phoneController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.neutral900 : AppColors.white;
    final borderColor = isDark ? AppColors.neutral800 : AppColors.cardBorder;
    final fieldBg = isDark ? AppColors.neutral800 : AppColors.cream;
    final textColor = isDark ? AppColors.neutral50 : AppColors.primary;

    InputDecoration buildInputDecoration(String hint) {
      return InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.grey),
        filled: true,
        fillColor: fieldBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isDark ? AppColors.mint : AppColors.primary,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      );
    }

    String? requiredValidator(String? value) {
      if (value == null || value.trim().isEmpty) {
        return l10n.fieldRequired;
      }
      return null;
    }

    String? phoneValidator(String? value) {
      final digits = (value ?? '').replaceAll(' ', '').trim();
      if (digits.isEmpty) return l10n.fieldRequired;
      final isValidEgyptian = RegExp(r'^01[0125][0-9]{8}$').hasMatch(digits);
      if (!isValidEgyptian) return l10n.phoneInvalid;
      return null;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 20,
                color: isDark ? AppColors.mint : AppColors.slateBlue,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.deliveryAddress,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.governorate,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.grey,
                          ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedGovernorate,
                      isExpanded: true,
                      dropdownColor: cardBg,
                      style: TextStyle(color: textColor, fontSize: 14),
                      decoration: buildInputDecoration(''),
                      items: governorates
                          .map(
                            (gov) => DropdownMenuItem(
                              value: gov,
                              child: Text(gov),
                            ),
                          )
                          .toList(),
                      onChanged: onGovernorateChanged,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.cityDistrict,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.grey,
                          ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: cityController,
                      style: TextStyle(color: textColor, fontSize: 14),
                      decoration: buildInputDecoration(l10n.cityDistrictHint),
                      validator: requiredValidator,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.streetBuilding,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.grey,
                ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: streetController,
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: buildInputDecoration(l10n.streetBuildingHint),
            validator: requiredValidator,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.egyptianPhone,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.grey,
                ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: buildInputDecoration(l10n.egyptianPhoneHint),
            validator: phoneValidator,
          ),
        ],
      ),
    );
  }
}
