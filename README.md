# Module 10 Authentication Demo

Flutter demo project for Module 10: Authentication, Session Management, and Notifications.

## Demo Coverage

- Demo 10.1: mock backend login (`student@example.com / password123`) with form validation and protected navigation.
- Demo 10.1.R: real API login with DummyJSON (`emilys / emilyspass`) and HTTP error handling.
- Demo 10.2: signup flow reusing `AuthService` with field and cross-field validation.
- Demo 10.3: session persistence with `SharedPreferences`, splash auto-login, logout, and expiry handling.
- Demo 10.4: Firebase Authentication + Google Sign-In, profile display, and Firebase/Google logout.
- Demo 10.5: local notification after successful authentication.

## Android Package

- Application ID / package name: `com.example.lab10_full`

## Run

```powershell
flutter pub get
flutter run
```

## Verify

```powershell
flutter analyze
flutter test
flutter build apk --debug
```
