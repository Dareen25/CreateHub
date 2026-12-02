import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:createhub/config/di/di.dart';
import 'package:createhub/core/constants/color_manager.dart';
import 'package:createhub/features/auth/forget_password/presentation/cubit/forget_password_cubit.dart';
import 'package:createhub/features/auth/shared/presentation/cubit/auth_operation_state.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_page_scaffold.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_primary_button.dart';
import 'package:createhub/features/auth/shared/presentation/widgets/auth_text_field.dart';
import 'package:createhub/l10n/generated/app_localizations.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<ForgetPasswordCubit>(),
    child: const _ResetForm(),
  );
}

class _ResetForm extends StatefulWidget {
  const _ResetForm();

  @override
  State<_ResetForm> createState() => _ResetFormState();
}

class _ResetFormState extends State<_ResetForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ForgetPasswordCubit, AuthOperationState>(
      builder: (context, state) => AuthPageScaffold(
        navigationTitle: l10n.forgotPasswordTitle,
        onBack: () => context.pop(),
        title: state.status == AuthStatus.success
            ? l10n.checkYourEmail
            : l10n.forgotPasswordTitle,
        subtitle: state.status == AuthStatus.success
            ? l10n.resetLinkInstructions
            : l10n.forgotPasswordSubtitle,
        formSpacing: 20,
        child: state.status == AuthStatus.success
            ? _ResetSuccessCard(message: l10n.resetEmailSent)
            : Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthTextField(
                      controller: _email,
                      label: l10n.emailLabel,
                      hint: l10n.emailHint,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.emailRequired;
                        }
                        if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                            .hasMatch(value.trim())) {
                          return l10n.emailInvalid;
                        }
                        return null;
                      },
                    ),
                    if (state.status == AuthStatus.failure) ...[
                      const SizedBox(height: 12),
                      Text(
                        _resetError(state.errorCode, l10n),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    AuthPrimaryButton(
                      label: l10n.sendResetEmail,
                      isLoading: state.status == AuthStatus.loading,
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<ForgetPasswordCubit>().sendPasswordReset(
                            _email.text.trim(),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ResetSuccessCard extends StatelessWidget {
  const _ResetSuccessCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.mark_email_read_outlined, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: AppColors.neutral700, height: 1.4),
          ),
        ),
      ],
    ),
  );
}

String _resetError(String? code, AppLocalizations l10n) => switch (code) {
  'invalid-email' => l10n.emailInvalid,
  // Firebase avoids exposing whether an account exists for this email.
  'user-not-found' => l10n.resetEmailSent,
  'network-request-failed' => l10n.authNetworkError,
  'too-many-requests' => l10n.authTooManyRequests,
  'firebase-not-configured' || 'no-app' => l10n.firebaseNotConfigured,
  _ => l10n.authGenericError,
};
