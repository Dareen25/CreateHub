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

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AuthCubit>(),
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
  final _shop = TextEditingController();
  final _phone = TextEditingController();
  final _bio = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isArtist = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _shop, _phone, _bio, _password, _confirm]) {
      c.dispose();
    }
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(title: l10n.registerTitle),
                  const SizedBox(height: 20),
                  Text(l10n.joinAs, style: theme.textTheme.labelSmall),
                  const SizedBox(height: 8),
                  _RoleToggle(
                    isArtist: _isArtist,
                    buyerLabel: l10n.roleBuyer,
                    artistLabel: l10n.roleArtistSeller,
                    onChanged: (v) => setState(() => _isArtist = v),
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _name,
                    label: l10n.fullNameLabel,
                    hint: 'Sara Ahmed',
                    keyboardType: TextInputType.name,
                    autofillHints: const [AutofillHints.name],
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.fullNameRequired
                        : null,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _email,
                    label: l10n.emailLabel,
                    hint: l10n.emailHint,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.emailRequired;
                      }
                      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch(v.trim())) {
                        return l10n.emailInvalid;
                      }
                      return null;
                    },
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: _isArtist
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: _StudioDetailsCard(
                              title: l10n.studioDetails,
                              children: [
                                AuthTextField(
                                  controller: _shop,
                                  label: l10n.shopNameLabel,
                                  hint: 'Nile Palette Studio',
                                  keyboardType: TextInputType.text,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? l10n.shopNameRequired
                                          : null,
                                ),
                                const SizedBox(height: 12),
                                AuthTextField(
                                  controller: _phone,
                                  label: l10n.egyptianPhoneLabel,
                                  hint: '010 1234 5678',
                                  keyboardType: TextInputType.phone,
                                  autofillHints: const [
                                    AutofillHints.telephoneNumber,
                                  ],
                                  validator: (v) {
                                    final p =
                                        (v ?? '').replaceAll(RegExp(r'\s'), '');
                                    return RegExp(r'^01[0125]\d{8}$')
                                            .hasMatch(p)
                                        ? null
                                        : l10n.phoneInvalid;
                                  },
                                ),
                                const SizedBox(height: 12),
                                AuthTextField(
                                  controller: _bio,
                                  label: l10n.artistBioLabel,
                                  hint: l10n.artistBioHint,
                                  keyboardType: TextInputType.multiline,
                                  textInputAction: TextInputAction.newline,
                                  maxLines: 3,
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _password,
                    label: l10n.passwordLabel,
                    hint: l10n.passwordHintMin,
                    isPassword: true,
                    validator: (v) {
                      if (v == null || v.isEmpty) return l10n.passwordRequired;
                      if (v.length < 8) return l10n.passwordTooShort;
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _confirm,
                    label: l10n.confirmPassword,
                    hint: l10n.confirmPasswordHint,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) =>
                        v != _password.text ? l10n.passwordsDoNotMatch : null,
                  ),
                  if (state.status == AuthStatus.failure)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        _registerError(state.errorCode, l10n),
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  const SizedBox(height: 20),
                  AuthPrimaryButton(
                    label: l10n.registerAction,
                    loading: state.status == AuthStatus.loading,
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        // TODO: pass name / role / studio details once the
                        // use case + repository support a profile.
                        context
                            .read<AuthCubit>()
                            .register(_email.text, _password.text);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  AuthGoogleButton(
                    label: l10n.signUpWithGoogle,
                    onPressed: () {
                      // TODO: wire Google sign-up
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Material(
            color: isDark ? const Color(0xFF232325) : Colors.white,
            shape: CircleBorder(
              side: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.canPop()
                  ? context.pop()
                  : context.go(RoutePath.loginRoute),
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.arrow_back, size: 18),
              ),
            ),
          ),
        ),
        Text(
          title,
          style: theme.textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _RoleToggle extends StatelessWidget {
  const _RoleToggle({
    required this.isArtist,
    required this.buyerLabel,
    required this.artistLabel,
    required this.onChanged,
  });

  final bool isArtist;
  final String buyerLabel;
  final String artistLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2C) : const Color(0xFFF1ECE6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Segment(
              label: buyerLabel,
              selected: !isArtist,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _Segment(
              label: artistLabel,
              selected: isArtist,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? cs.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? cs.onPrimary : cs.onSurface,
          ),
        ),
      ),
    );
  }
}

class _StudioDetailsCard extends StatelessWidget {
  const _StudioDetailsCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F1F21) : const Color(0xFFF3EEE8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.storefront_outlined, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

String _registerError(String? code, AppLocalizations l10n) => switch (code) {
  'email-already-in-use' => l10n.authEmailInUse,
  'weak-password' => l10n.passwordTooShort,
  'invalid-email' => l10n.emailInvalid,
  'operation-not-allowed' ||
  'firebase-not-configured' ||
  'no-app' => l10n.firebaseNotConfigured,
  'network-request-failed' => l10n.authNetworkError,
  'too-many-requests' => l10n.authTooManyRequests,
  _ => l10n.authGenericError,
};