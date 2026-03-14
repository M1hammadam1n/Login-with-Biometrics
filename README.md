# Biometric Auth Mini App

A clean Flutter authentication demo that uses `local_auth` for biometric login and `flutter_secure_storage` for the persisted session token.

## Features

- Login screen with a centered `Login with Biometrics` button
- Support checks for available biometrics such as fingerprint and Face ID
- Secure token persistence with `flutter_secure_storage`
- Automatic session restore on app launch
- Home screen with logout action
- Material 3 UI with responsive card-based layouts

## Project Structure

```text
lib/
├── main.dart
├── screens/
│   ├── home_screen.dart
│   └── login_screen.dart
└── services/
    ├── biometric_service.dart
    └── storage_service.dart
```

## Dependencies

- `local_auth: ^3.0.1`
- `flutter_secure_storage: ^10.0.0`

## Run Instructions

1. Install packages:

   ```bash
   flutter pub get
   ```

2. Run the app on a supported device or simulator:

   ```bash
   flutter run
   ```

## Platform Notes

### Android

- `android.permission.USE_BIOMETRIC` and `android.permission.USE_FINGERPRINT` are declared in [AndroidManifest.xml](/d:/test_auth/android/app/src/main/AndroidManifest.xml).
- `MainActivity` extends `FlutterFragmentActivity`, which `local_auth` requires.
- `minSdk` is set to `24`.
- The Gradle wrapper defaults to a repo-local cache at `.gradle-user-home/` to avoid corrupted global Gradle caches on Windows.

### iOS

- Face ID usage text is declared in [Info.plist](/d:/test_auth/ios/Runner/Info.plist).
- The iOS deployment target is `13.0`.
- A `Podfile` is included for CocoaPods integration.
- Keychain access is configured in [Runner.entitlements](/d:/test_auth/ios/Runner/Runner.entitlements).

## Notes

- `local_auth` does not provide web support. On unsupported platforms, the app shows a clear error message instead of attempting biometric authentication.
