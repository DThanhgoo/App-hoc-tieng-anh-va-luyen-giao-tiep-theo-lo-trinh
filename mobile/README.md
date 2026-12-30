# English Learning (Flutter Android)

## Toolchain

- Flutter 3.50.1 stable
- Dart 3.14.0
- Android emulator or device with Android API 35 available for the verified setup

The `.fvmrc` pins Flutter 3.50.1 for contributors using FVM; FVM is optional.
The Dart SDK constraint accepts only Dart 3.14.0. Without FVM, select
Flutter 3.50.1 in the local SDK manager and verify with `flutter --version`.
The project's `pubspec.lock` records resolved dependencies.

## Run

From `mobile/`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d emulator-5554
```

The default development API URL targets the backend on the Android emulator:
`http://10.0.2.2:8080/api/v1`. To use another development backend, supply a
different URL to `AppConfig.dev(customBaseUrl: ...)`. Check connectivity with
`GET http://10.0.2.2:8080/api/v1/health`.

The main Android manifest grants Internet access. Cleartext HTTP is enabled
only by the debug manifest for local development; production must use HTTPS.
No Firebase client configuration is included yet, so the current auth
repository is a development stub and does not provide real authentication.
