# Cafind Mobile

Flutter application for finding cafes in Malang. Built for PBL Semester 5, Group 2.

## Current features

- Onboarding and Google sign-in with Firebase Authentication.
- Home, cafe details, map, and search screens.
- Profile, saved cafes, review, and settings screens.
- Shared cafe cards, ratings, review chips, and busy-time indicators.
- Theme and language settings with Riverpod.

The app is still in development. Some screens use sample data while backend integration is being completed.

## Project structure

```text
android/                  Android app and Firebase configuration
ios/                      iOS app configuration
lib/
  main.dart               App entry point
  firebase_options.dart   Firebase platform options
  core/
    constants/            Colors, theme, and endpoint constants
    localization/         App text and language helpers
    router/               Navigation and authentication redirects
    utils/                Shared helpers
  data/models/            Cafe and review DTOs, including aspect sentiment
  domain/entities/        Cafe and review entities
  presentation/
    models/               Models used by the UI
    providers/            Authentication, theme, language, and sample data
    screens/              Onboarding, login, home, detail, map, search, and profile
    widgets/              Reusable UI components
pubspec.yaml              Flutter dependencies and assets
```

## Development

Install Flutter with a Dart SDK compatible with `pubspec.yaml`, then run:

```bash
flutter pub get
flutter run
```

For Google sign-in, use the matching Firebase project configuration and register the signing certificate for the Android build. Platform setup must be completed before testing sign-in on a device.
