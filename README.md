# CreateHub

CreateHub is a Flutter marketplace for art supplies, DIY and maker tools, handmade gifts, and artworks. Customers can browse the catalog, save favorites, manage their cart, place orders, and ask an AI shopping assistant for recommendations.

## Features

- Email/password authentication and password reset.
- Product and artwork discovery, bilingual search, filters and sorting.
- Account-specific favorites stored in Cloud Firestore.
- Shopping cart with quantity controls, promo codes and item-count badge.
- Checkout, order confirmation and order tracking.
- Gemini-powered shopping assistant with catalog-based recommendations and direct cart integration.
- English and Arabic localization and light/dark themes.

Checkout records the chosen payment method; live payment processing is not implemented in the reviewed branch.

## Requirements

- Flutter 3.47 or later and Dart 3.13 or later.
- Git, Android Studio, Android SDK and a compatible JDK (Java 17 compilation target).
- Android emulator or connected device.
- Internet access and authorized access to the shared Firebase project.

## Run locally

Use the [fix/demo-clean branch](https://github.com/Dareen25/CreateHub/tree/fix/demo-clean) for the current integrated demo. The default `main` branch is not the demo version.

```bash
git clone -b fix/demo-clean https://github.com/Dareen25/CreateHub.git
cd CreateHub
flutter pub get
flutter gen-l10n
flutter devices
flutter run
```

## Firebase configuration

The integration branch includes `lib/firebase_options.dart` for Android, iOS, Web and Windows. Android is the development target demonstrated by the team. If the configuration needs to be regenerated, install the FlutterFire CLI and select the authorized Firebase project:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Enable Email/Password authentication, configure Cloud Firestore and Firebase AI Logic, and prepare the `categories`, `products` and `artworks` collections. Favorites are stored under `users/{uid}/favorites`; orders are stored in `orders`.

The app activates App Check debug providers in debug mode. When required, register the debug token from the local runtime logs in Firebase Console > App Check > Manage debug tokens. Keep tokens private. Production App Check providers, Firestore rules and release signing must be reviewed before distribution.

## Project layout

```text
lib/
  main.dart            App initialization and shared providers
  core/                Routing, themes and common resources
  config/              Dependency injection and shared services
  features/            Feature modules
  l10n/                Arabic and English localization
  firebase_options.dart
assets/                Images, icons and fonts
test/                  Automated test sources
```

The application uses Flutter Bloc/Cubit for state management, GetIt for dependency injection, GoRouter for navigation, and Firebase SDKs for backend access. The AI assistant uses Firebase AI Logic with `gemini-3.5-flash-lite`, structured JSON responses, catalog validation and a one-minute in-memory cache.

## Testing

The automated tests are maintained on `test/unit-testing`, based on `fix/demo-clean`. Publish the testing branch to GitHub before using the remote clone command below.

```bash
git clone -b test/unit-testing https://github.com/Dareen25/CreateHub.git CreateHub-tests
cd CreateHub-tests
flutter pub get
flutter gen-l10n
```

Run the validated suites:

```bash
flutter test test/discovery_logic_test.dart
flutter test test/chatbot_product_test.dart
flutter test test/cart_cubit_test.dart
flutter test test/auth_validation_test.dart
flutter test test/favorites_widget_test.dart
flutter test test/checkout_widget_test.dart
flutter test test/order_model_test.dart
```

| Suite | Type | Passed | Scope |
|---|---|---:|---|
| Discovery | Unit | 11/11 | Parsing, visibility, search, filtering, sorting |
| Chatbot | Unit | 6/6 | Product and artwork parsing, stock, missing fields |
| Cart | Unit | 9/9 | Item updates, stock limits, promo codes |
| Authentication | Unit | 9/9 | Email, password and name validation |
| Favorites | Widget | 5/5 | Product rendering, callbacks, stock and Arabic display |
| Checkout | Widget | 4/4 | Delivery and payment option cards and callbacks |
| Orders | Unit | 4/4 | Order-item parsing and serialization |
| Total | | 48/48 | 39 unit and 9 isolated widget tests |

These results were observed in individual suite runs. The tests use local data and callbacks rather than live Firebase or Gemini. The existing `test/widget_test.dart` suite separately failed all six cases because Firebase was not initialized in its test environment (`[core/no-app]`). Including that suite, 48 of 54 executed tests passed. A missing `assets/icons/` directory declaration was reported but did not prevent the seven validated suites from passing.

Static analysis also passed for these two targets during development:

```bash
flutter analyze lib/features/chatbot
flutter analyze lib/features/cart/presentation/cart_actions.dart
```

## Android development APK

```bash
flutter build apk --debug
```

The generated development APK is located at `build/app/outputs/flutter-apk/app-debug.apk` after a successful build. No APK has been prepared for delivery, and no deployment URL has been confirmed. Run the demo from source using the instructions above. The debug APK is intended for demonstration, not production distribution.

## Collaboration

The shared integration branch is `fix/demo-clean`. Feature-specific changes are developed on separate branches and integrated through merges and pull requests. Use focused commits and review changes before pushing.
