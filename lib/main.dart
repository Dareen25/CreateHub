import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/di/di.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/cart/presentation/cubit/cart_cubit.dart';
import 'features/profile/presentation/app_preferences.dart';
import 'firebase_options.dart';
import 'l10n/generated/app_localizations.dart';

import 'features/favorites/data/repositories/favorites_repository.dart';
import 'features/favorites/presentation/cubit/favorites_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Activate Firebase App Check for debugging
  try {
    if (kDebugMode) {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: const AndroidDebugProvider(),
        providerApple: const AppleDebugProvider(),
        providerWeb: WebDebugProvider(),
      );
    }
  } catch (e) {
    debugPrint('App Check Error: $e');
  }

  // Keep the team's dependency injection setup.
  await configureDependencies();
  await AppPreferences.instance.load();

  runApp(const CreateHubApp());
}

class CreateHubApp extends StatelessWidget {
  const CreateHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = AppPreferences.instance;

    return BlocProvider.value(
      value: getIt<CartCubit>(),
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: prefs.themeMode,
        builder: (context, themeMode, _) {
          return ValueListenableBuilder<Locale?>(
            valueListenable: prefs.locale,
            builder: (context, locale, _) {
              return StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                builder: (context, snapshot) {
                  final user = snapshot.data;

                  final app = MaterialApp.router(
                    title: 'CreateHub',
                    debugShowCheckedModeBanner: false,
                    theme: AppTheme.lightTheme,
                    darkTheme: AppTheme.darkTheme,
                    themeMode: themeMode,
                    locale: locale,
                    routerConfig: AppRouter.goRouter,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                  );

                  // Authentication screens do not require FavoritesCubit.
                  if (user == null) {
                    return app;
                  }

                  // Provide favorites for the authenticated user.
                  return BlocProvider(
                    key: ValueKey(user.uid),
                    create: (context) {
                      final repository = FavoritesRepository(
                        firestore: FirebaseFirestore.instance,
                        userId: user.uid,
                      );

                      return FavoritesCubit(repository)..getFavorites();
                    },
                    child: app,
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
