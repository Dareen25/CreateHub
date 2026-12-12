import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/di.dart';
import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_widgets.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AuthCubit>(),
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
    final theme = Theme.of(context);
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.success) context.go(RoutePath.homeRoute);
      },
      builder: (context, state) => Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minHeight: constraints.maxHeight - 48),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AuthBrandHeader(),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          l10n.loginTitle,
                          style: theme.textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(l10n.loginSubtitle,
                            style: theme.textTheme.bodySmall),
                        const Spacer(),
                        AuthTextField(
                          controller: _email,
                          label: l10n.emailLabel,
                          hint: l10n.emailHint,
                          validator: (v) => _validEmail(v, l10n),
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _password,
                          label: l10n.passwordLabel,
                          hint: l10n.passwordHint,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: (v) => (v == null || v.isEmpty)
                              ? l10n.passwordRequired
                              : null,
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton(
                            onPressed: () =>
                                context.push(RoutePath.forgotPasswordRoute),
                            child: Text(
                              l10n.forgotPassword,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (state.status == AuthStatus.failure)
                          _ErrorMessage(
                              message: _authError(state.errorCode, l10n)),
                        const SizedBox(height: 8),
                        AuthPrimaryButton(
                          label: l10n.loginAction,
                          loading: state.status == AuthStatus.loading,
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              context
                                  .read<AuthCubit>()
                                  .signIn(_email.text, _password.text);
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        AuthOrDivider(text: l10n.orDivider),
                        const SizedBox(height: 16),
                        AuthGoogleButton(
                          label: l10n.continueWithGoogle,
                          onPressed: () {
                            // TODO: wire Google sign-in
                          },
                        ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l10n.newToCreateHub,
                                style: theme.textTheme.bodySmall),
                            InkWell(
                              onTap: () =>
                                  context.push(RoutePath.registerRoute),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Text(
                                  l10n.createAccount,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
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