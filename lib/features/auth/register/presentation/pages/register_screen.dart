import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:createhub/config/di/di.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/router/route_path.dart';
import 'package:createhub/features/auth/register/presentation/cubit/register_cubit.dart';
import 'package:createhub/features/auth/shared/presentation/cubit/auth_operation_state.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_google_button.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_or_divider.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_page_scaffold.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_primary_button.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_text_field.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

enum _RegistrationRole { buyer, artistSeller }

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RegisterCubit>(),
    child: const _RegisterForm(),
  );
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _shopName = TextEditingController();
  final _phone = TextEditingController();
  final _bio = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  _RegistrationRole _role = _RegistrationRole.artistSeller;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _shopName.dispose();
    _phone.dispose();
    _bio.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<RegisterCubit, AuthOperationState>(
      listener: (context, state) {
        if (state.status == AuthStatus.success) context.go(RoutePath.homeRoute);
      },
      builder: (context, state) => AuthPageScaffold(
        navigationTitle: l10n.registerAction,
        onBack: () => context.pop(),
        title: l10n.registerTitle,
        subtitle: '',
        formSpacing: 16,
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.haveAccountLogin,
              style: const TextStyle(fontSize: 11, color: AppColors.neutral500),
            ),
            TextButton(
              onPressed: () => context.go(RoutePath.loginRoute),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.black,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
              child: Text(l10n.loginAction),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.joinAsPrompt, style: const TextStyle(fontSize: 11)),
              const SizedBox(height: 7),
              _RoleSelector(
                role: _role,
                buyerLabel: l10n.buyerRole,
                artistSellerLabel: l10n.artistSellerRole,
                onChanged: (role) => setState(() => _role = role),
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _name,
                label: l10n.fullName,
                hint: l10n.fullNameHint,
                textCapitalization: TextCapitalization.words,
                validator: (value) => _required(value, l10n),
              ),
              const SizedBox(height: 12),
              AuthTextField(
                controller: _email,
                label: l10n.emailLabel,
                hint: l10n.emailHint,
                keyboardType: TextInputType.emailAddress,
                validator: (value) => _validEmail(value, l10n),
              ),
              if (_role == _RegistrationRole.artistSeller) ...[
                const SizedBox(height: 12),
                _StudioDetails(
                  shopName: _shopName,
                  phone: _phone,
                  bio: _bio,
                  l10n: l10n,
                ),
              ],
              const SizedBox(height: 12),
              AuthTextField(
                controller: _password,
                label: l10n.passwordLabel,
                hint: l10n.passwordHint,
                isPassword: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.passwordRequired;
                  }
                  if (value.length < 8) return l10n.passwordTooShort;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              AuthTextField(
                controller: _confirm,
                label: l10n.confirmPassword,
                hint: l10n.confirmPasswordHint,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (value) =>
                    value != _password.text ? l10n.passwordsDoNotMatch : null,
              ),
              if (state.status == AuthStatus.failure) ...[
                const SizedBox(height: 12),
                Text(
                  _registerError(state.errorCode, l10n),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 18),
              AuthPrimaryButton(
                label: l10n.registerAction,
                isLoading: state.status == AuthStatus.loading,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    context.read<RegisterCubit>().register(
                      email: _email.text,
                      password: _password.text,
                      fullName: _name.text,
                      role: switch (_role) {
                        _RegistrationRole.buyer => 'buyer',
                        _RegistrationRole.artistSeller => 'artist_seller',
                      },
                      shopName: _role == _RegistrationRole.artistSeller
                          ? _shopName.text
                          : null,
                      phoneNumber: _role == _RegistrationRole.artistSeller
                          ? _phone.text
                          : null,
                      bio: _role == _RegistrationRole.artistSeller
                          ? _bio.text
                          : null,
                    );
                  }
                },
              ),
              const SizedBox(height: 12),
              AuthOrDivider(label: l10n.orDivider),
              const SizedBox(height: 12),
              AuthGoogleButton(
                label: l10n.signUpWithGoogle,
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.googleSignInNotAvailable)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleSelector extends StatelessWidget {
  const _RoleSelector({
    required this.role,
    required this.buyerLabel,
    required this.artistSellerLabel,
    required this.onChanged,
  });

  final _RegistrationRole role;
  final String buyerLabel;
  final String artistSellerLabel;
  final ValueChanged<_RegistrationRole> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        _RoleOption(
          label: buyerLabel,
          selected: role == _RegistrationRole.buyer,
          onTap: () => onChanged(_RegistrationRole.buyer),
        ),
        _RoleOption(
          label: artistSellerLabel,
          selected: role == _RegistrationRole.artistSeller,
          onTap: () => onChanged(_RegistrationRole.artistSeller),
        ),
      ],
    ),
  );
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.white : AppColors.neutral700,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _StudioDetails extends StatelessWidget {
  const _StudioDetails({
    required this.shopName,
    required this.phone,
    required this.bio,
    required this.l10n,
  });

  final TextEditingController shopName;
  final TextEditingController phone;
  final TextEditingController bio;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.storefront_outlined,
              color: AppColors.slateBlue,
              size: 17,
            ),
            const SizedBox(width: 7),
            Text(
              l10n.studioDetails,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.black,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        AuthTextField(
          controller: shopName,
          label: l10n.shopName,
          hint: l10n.shopNameHint,
          textCapitalization: TextCapitalization.words,
          validator: (value) => _required(value, l10n),
        ),
        const SizedBox(height: 10),
        AuthTextField(
          controller: phone,
          label: l10n.egyptianPhone,
          hint: l10n.phoneHint,
          keyboardType: TextInputType.phone,
          validator: (value) {
            final digits = value?.replaceAll(RegExp(r'\D'), '') ?? '';
            if (digits.isEmpty) return l10n.fieldRequired;
            if (digits.length < 10 || digits.length > 12) {
              return l10n.phoneInvalid;
            }
            return null;
          },
        ),
        const SizedBox(height: 10),
        AuthTextField(
          controller: bio,
          label: l10n.artistBio,
          hint: l10n.artistBioHint,
          minLines: 2,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) => _required(value, l10n),
        ),
      ],
    ),
  );
}

String? _required(String? value, AppLocalizations l10n) =>
    value == null || value.trim().isEmpty ? l10n.fieldRequired : null;

String? _validEmail(String? value, AppLocalizations l10n) {
  if (value == null || value.trim().isEmpty) return l10n.emailRequired;
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())) {
    return l10n.emailInvalid;
  }
  return null;
}

String _registerError(String? code, AppLocalizations l10n) => switch (code) {
  'email-already-in-use' => l10n.authEmailInUse,
  'weak-password' => l10n.passwordTooShort,
  'invalid-email' => l10n.emailInvalid,
  'operation-not-allowed' ||
  'firebase-not-configured' ||
  'no-app' => l10n.firebaseNotConfigured,
  'profile-save-failed' => l10n.authProfileSaveFailed,
  'network-request-failed' => l10n.authNetworkError,
  'too-many-requests' => l10n.authTooManyRequests,
  _ => l10n.authGenericError,
};
