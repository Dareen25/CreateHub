# Firebase Authentication setup

This checkout is now connected to Firebase project `createhub-12dcc`. FlutterFire generated `lib/firebase_options.dart`, and Android is configured with `android/app/google-services.json` for package `com.example.createhub`. Email/Password is enabled in Firebase Authentication.

For a fresh checkout, keep the generated Firebase files. To reconfigure or add a platform:

1. Open the Firebase Console and select the Firebase project for CreateHub.
2. Confirm **Authentication → Sign-in method → Email/Password** is enabled.
3. In the project root, run `dart pub global activate flutterfire_cli` if the FlutterFire CLI is not installed.
4. Run `flutterfire configure` and select the platforms used by CreateHub. It regenerates `lib/firebase_options.dart` and updates the native setup.
5. Run `flutter pub get`, then `flutter run`.

The app can still open before setup. If a user opens an auth screen before Firebase is linked, it displays a localized setup message instead of crashing. For production, keep Firebase security rules and account settings configured in the Firebase Console.

## Feature structure

```text
lib/features/auth/
  data/
    datasources/firebase_auth_data_source.dart
    repositories/auth_repository_impl.dart
  domain/
    entities/auth_user.dart
    failures/auth_failure.dart
    repositories/auth_repository.dart
  login/
    domain/usecases/sign_in.dart
    presentation/cubit/login_cubit.dart
    presentation/pages/login_screen.dart
  register/
    domain/usecases/register_account.dart
    presentation/cubit/register_cubit.dart
    presentation/pages/register_screen.dart
  forget_password/
    domain/usecases/send_password_reset.dart
    presentation/cubit/forget_password_cubit.dart
    presentation/pages/forgot_password_screen.dart
  shared/presentation/
    cubit/{auth_operation_cubit,auth_operation_state}.dart
    widgets/{auth_page_scaffold,auth_text_field}.dart
```

Each auth flow owns its screen, Cubit, and use case. Shared Firebase data access, repository contracts, domain models, operation state, and form widgets live under `auth/` and are reused by the three flows. GetIt wires the flows in `lib/config/di/di.dart`; GoRouter exposes their screens.
