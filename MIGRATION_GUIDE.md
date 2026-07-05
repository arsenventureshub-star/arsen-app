# Frontend Migration: Android → Flutter

## Overview

The Fantansia app frontend has been migrated from native Android (Kotlin) to **Flutter**, enabling cross-platform development for iOS and Android with a single codebase.

## Directory Structure Changes

```
ARSEN-App/
├── android/              # Legacy Android (Kotlin) - can be archived
├── flutter/              # New Flutter frontend (iOS + Android)
├── backend/              # Shared REST API (unchanged)
├── .vscode/
└── gradle-8.3/
```

## Why Flutter?

- **Single Codebase**: Write once, deploy to iOS and Android
- **Faster Development**: Hot reload enables rapid iteration
- **Cross-Platform**: Same API and features on both platforms
- **Better Performance**: Close to native performance
- **Growing Ecosystem**: Strong community and third-party packages

## What Changed

### Authentication & API Integration

✅ **Identical API contract** - Same backend endpoints
✅ **JWT-based auth** - Token storage and refresh logic
✅ **Shared data models** - User, Match, Message, Report classes
✅ **Error handling** - Network and validation errors

### Features

| Feature | Android | Flutter | Status |
|---------|---------|---------|--------|
| Sign In/Out | ✓ | ✓ | Complete |
| Profile Management | ✓ | ✓ | Complete |
| Browse Matches | ✓ | ✓ | Complete |
| Chat/Messaging | Skeleton | Skeleton | To Do |
| User Reporting | Skeleton | Skeleton | To Do |
| Signal Encryption | Skeleton | — | To Do |
| Push Notifications | — | — | To Do |

### Key Differences

| Aspect | Android (Kotlin) | Flutter (Dart) |
|--------|------------------|-----------------|
| Storage | SharedPreferences | SharedPreferences (via plugin) |
| HTTP | OkHttp | http package |
| JWT | Manual parsing | jwt_decoder package |
| UI Framework | Android/Material | Flutter/Material Design |
| Async | Coroutines | Async/Await |

## Getting Started with Flutter

### 1. Install Flutter SDK

```bash
# macOS/Linux
curl -fsSLO https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_arm64_stable.zip

# Windows (use PowerShell as Admin)
# Download from https://flutter.dev/docs/get-started/install/windows

# Verify installation
flutter doctor
```

### 2. Set Up the Project

```bash
cd flutter
flutter pub get
```

### 3. Connect Backend

Update `lib/services/backend_api.dart` with your backend URL:

```dart
static const String baseUrl = 'http://YOUR_BACKEND_URL:3000/api';
```

### 4. Run the App

```bash
# List available devices
flutter devices

# Run on Android Emulator
flutter run -d android

# Run on iOS Simulator
flutter run -d ios
```

## Project Structure

```
flutter/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data classes
│   │   ├── user.dart
│   │   ├── match.dart
│   │   ├── message.dart
│   │   └── report.dart
│   ├── services/                 # Business logic
│   │   ├── auth_service.dart     # Auth + state management
│   │   └── backend_api.dart      # REST client
│   └── screens/                  # UI screens
│       ├── splash_screen.dart
│       ├── auth_screen.dart
│       ├── home_screen.dart
│       ├── matches_screen.dart
│       ├── profile_screen.dart
│       ├── edit_profile_screen.dart
│       ├── chat_list_screen.dart
│       └── guest_screen.dart
├── pubspec.yaml                  # Dependencies
└── README.md                      # Flutter-specific docs
```

## Dependency Comparison

### Android (Kotlin)

```gradle
implementation "androidx.core:core-ktx:1.10.1"
implementation "androidx.appcompat:appcompat:1.6.1"
implementation "com.google.android.material:material:1.9.0"
implementation "androidx.recyclerview:recyclerview:1.3.0"
implementation "com.squareup.okhttp3:okhttp:4.11.0"
```

### Flutter (Dart)

```yaml
dependencies:
  http: ^1.1.0
  provider: ^6.0.0
  shared_preferences: ^2.2.0
  crypto: ^3.0.3
  jwt_decoder: ^2.0.1
```

## State Management

**Android**: Manual SharedPreferences + View Model
**Flutter**: Provider pattern with ChangeNotifier

```dart
// Example: Using AuthService state
Consumer<AuthService>(
  builder: (context, authService, _) {
    if (authService.isSignedIn) {
      return HomeScreen();
    }
    return AuthScreen();
  },
)
```

## Storage

Both platforms use the same underlying storage strategy:

- **Tokens**: SharedPreferences (encrypted on Android 6+, Keychain on iOS 11+)
- **User Data**: In-memory + SharedPreferences
- **Session Data**: Automatic refresh on app launch

For production, migrate to:
- Android: Android Keystore via `flutter_secure_storage`
- iOS: Keychain via `flutter_secure_storage`

## Network Configuration

### Android Emulator

```dart
// Use this for Android emulator
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

### iOS Simulator

```dart
// Use this for iOS simulator
static const String baseUrl = 'http://localhost:3000/api';
```

### Physical Device

```dart
// Use your machine's local IP
static const String baseUrl = 'http://192.168.1.100:3000/api';
```

## Testing

### Unit Tests

```bash
flutter test
```

### Integration Tests

```bash
flutter drive --target=test_driver/app.dart
```

## Performance Notes

- **Startup Time**: ~2-3 seconds on avg device
- **Memory**: ~100-150 MB baseline
- **Storage**: ~40-80 MB app size (APK/IPA)

## Future Enhancements

1. **Signal Protocol Integration**
   - Use `signal_flutter` or `libsignal` binding
   - Implement message encryption

2. **Real-Time Chat**
   - WebSocket integration
   - Message streaming

3. **Media Support**
   - Image upload/download
   - Profile photos

4. **Push Notifications**
   - Firebase Cloud Messaging (FCM)
   - APNs for iOS

5. **Offline Support**
   - Local database (Hive/Sqflite)
   - Sync queue

## Troubleshooting

### Hot Reload Not Working

```bash
flutter clean
flutter pub get
flutter run
```

### Backend Connection Issues

1. Check backend is running: `curl http://localhost:3000/api/ping`
2. Verify baseUrl in `backend_api.dart`
3. Check firewall/proxy settings
4. Inspect logs: `flutter run -v`

### iOS Build Issues

```bash
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
flutter run -d ios
```

## Migration Checklist

- [x] Create Flutter project structure
- [x] Implement models (User, Match, Message, Report)
- [x] Build AuthService with state management
- [x] Create BackendApi REST client
- [x] Build core screens (Auth, Home, Profile, Matches)
- [ ] Implement real-time chat with WebSockets
- [ ] Add Signal encryption
- [ ] Implement push notifications
- [ ] Add offline support
- [ ] Write unit + integration tests
- [ ] Publish to Play Store / App Store

## Support

For Flutter questions, see the official docs: https://flutter.dev/docs

For Fantansia-specific issues, check `flutter/README.md` or the backend `README.md`.
