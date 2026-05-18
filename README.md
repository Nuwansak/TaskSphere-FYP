# TaskSphere

TaskSphere is an inclusive on-demand assistance platform built with Flutter. It supports customer and service-provider roles, Firebase backend integration, voice-driven booking, analytics, notifications, and profile verification flows.

## Key Features

- Role-based onboarding: Customer, Service Provider, and Admin support
- Firebase integration for Authentication, Firestore, Storage, and Messaging
- Voice booking with speech recognition and text fallback using `speech_to_text` and `flutter_tts`
- Customer service discovery, booking management, and profile pages
- Service provider dashboards for service cards, bookings, verification, and health metrics
- Admin analytics dashboard for monitoring platform activity
- Local and remote backend support via `BackendMode.mock` / `BackendMode.firebase`

## Project Structure

- `lib/main.dart` — App entry point and user role navigation
- `lib/core/` — Global theme, backend service locator, constants, utilities, and Firebase clients
- `lib/features/` — Feature modules for auth, bookings, chat, customer, worker, voice booking, analytics, notifications, verification, and health dashboard
- `lib/shared/` — Reusable widgets and shared UI components
- `lib/firebase_options.dart` — Generated Firebase configuration for supported platforms

## Dependencies

This app uses the following main packages:

- `provider`
- `firebase_core`, `cloud_firestore`, `firebase_auth`, `firebase_storage`, `firebase_messaging`
- `speech_to_text`, `flutter_tts`
- `connectivity_plus`, `http`, `geolocator`, `image_picker`
- `intl`, `uuid`, `shared_preferences`, `permission_handler`

## Getting Started

### Prerequisites

- Flutter SDK 3.11 or newer
- A configured device or emulator
- Optional: Firebase project credentials if you plan to run against your own Firebase backend

### Install dependencies

```bash
flutter pub get
```

### Run the app

```bash
flutter run
```

To run on a specific device:

```bash
flutter run -d <device_id>
```

## Firebase Setup

The project currently initializes Firebase using `lib/firebase_options.dart` and the `tasksphere-3ca30` project settings.

If you want to use a different Firebase project:

1. Update `lib/firebase_options.dart` via `flutterfire configure` or manual configuration
2. Add your `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`
3. Enable Firebase Authentication, Firestore, Storage, and Cloud Messaging in the Firebase console

## Backend Modes

The app currently boots with `BackendMode.firebase` in `lib/main.dart`.

To switch to mock backend data for development or UI work, change the bootstrap mode to:

```dart
final backend = BackendServiceLocator.bootstrap(
  mode: BackendMode.mock,
);
```

## Testing

Run tests with:

```bash
flutter test
```

## Notes

- This repository includes support for Android, iOS, web, Linux, macOS, and Windows
- Keep the Firebase configuration files synchronized with your project when switching environments
