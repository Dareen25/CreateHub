import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:createhub/config/di/di.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/core/router/route_path.dart';
import 'package:createhub/features/auth/login/presentation/cubit/login_cubit.dart';
import 'package:createhub/features/auth/shared/presentation/cubit/auth_operation_state.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_google_button.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_or_divider.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_page_scaffold.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_primary_button.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_text_field.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<LoginCubit>(),
    child: const _LoginForm(),
  );
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<LoginCubit, AuthOperationState>(
      listener: (context, state) {
        if (state.status == AuthStatus.success) context.go(RoutePath.homeRoute);
      },
      builder: (context, state) => AuthPageScaffold(
        showBrand: true,
        formSpacing: 88,
        title: l10n.loginTitle,
        subtitle: l10n.loginSubtitle,
        footer: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.newToCreateHub,
              style: const TextStyle(fontSize: 11, color: AppColors.neutral500),
            ),
            TextButton(
              onPressed: () => context.push(RoutePath.registerRoute),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.black,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
              child: Text(l10n.registerAction),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                controller: _email,
                label: l10n.emailLabel,
                hint: l10n.emailHint,
                keyboardType: TextInputType.emailAddress,
                validator: (value) => _validEmail(value, l10n),
              ),
              const SizedBox(height: 16),
              AuthTextField(
                controller: _password,
                label: l10n.passwordLabel,
                hint: l10n.passwordHint,
                isPassword: true,
                validator: (value) => (value == null || value.isEmpty)
                    ? l10n.passwordRequired
                    : null,
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => context.push(RoutePath.forgotPasswordRoute),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.black,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: Text(l10n.forgotPassword),
                ),
              ),
              if (state.status == AuthStatus.failure)
                _ErrorMessage(message: _authError(state.errorCode, l10n)),
              AuthPrimaryButton(
                label: l10n.loginAction,
                isLoading: state.status == AuthStatus.loading,
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    context.read<LoginCubit>().signIn(
                      _email.text,
                      _password.text,
                    );
                  }
                },
              ),
              const SizedBox(height: 14),
              AuthOrDivider(label: l10n.orDivider),
              const SizedBox(height: 14),
              AuthGoogleButton(
                label: l10n.continueWithGoogle,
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

String? _validEmail(String? value, AppLocalizations l10n) {
  if (value == null || value.trim().isEmpty) return l10n.emailRequired;
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())) {
    return l10n.emailInvalid;
  }
  return null;
}

String _authError(String? code, AppLocalizations l10n) => switch (code) {
  'user-not-found' ||
  'wrong-password' ||
  'invalid-credential' => l10n.authInvalidCredentials,
  'invalid-email' => l10n.emailInvalid,
  'user-disabled' => l10n.authUserDisabled,
  'too-many-requests' => l10n.authTooManyRequests,
  'network-request-failed' => l10n.authNetworkError,
  'firebase-not-configured' || 'no-app' => l10n.firebaseNotConfigured,
  _ => l10n.authGenericError,
};

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}
