import 'package:createhub/features/discovery/presentation/widgets/section_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_path.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/presentation/cubit/session_cubit.dart';
import 'profile_screen.dart';

/// The page behind the "Profile" navbar tab.
/// Signed out -> guest card with Login / Sign Up. Signed in -> ProfileScreen.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SessionCubit, SessionState>(
        builder: (context, session) {
          if (session.isLoading) {
            return const Scaffold(
              bottomNavigationBar: SectionNavBar(profileSelected: true),
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = session.user;
          return user == null
              ? const _GuestProfile()
              : ProfileScreen(user: user);
        },
      );
}

class _GuestProfile extends StatelessWidget {
  const _GuestProfile();
  

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
        bottomNavigationBar: const SectionNavBar(profileSelected: true),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: scheme.surfaceContainerHighest,
                    child: Icon(Icons.person_outline, size: 44,
                        color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.guestProfileTitle,
                    textAlign: TextAlign.center,
                    style: text.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.guestProfileSubtitle,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: () => context.push(RoutePath.loginRoute),
                    child: Text(l10n.loginAction),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.push(RoutePath.registerRoute),
                    child: Text(l10n.registerAction),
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
