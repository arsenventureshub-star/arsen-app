## Quick Start: Flutter Frontend

### Prerequisites

- **Flutter 3.0+**: [Install here](https://flutter.dev/docs/get-started/install)
- **Backend API Running**: `cd ../backend && npm start`
- **Device/Emulator**: Android Emulator, iOS Simulator, or physical device

### Setup (5 minutes)

```bash
# 1. Navigate to flutter directory
cd flutter

# 2. Get dependencies
flutter pub get

# 3. Update backend URL (if not localhost)
# Edit: lib/services/backend_api.dart
# Change: static const String baseUrl = 'http://YOUR_IP:3000/api'

# 4. Run the app
flutter run

# For specific device:
flutter run -d android      # Android Emulator
flutter run -d ios          # iOS Simulator
```

### Backend URL Reference

| Platform | URL |
|----------|-----|
| **Android Emulator** | `http://10.0.2.2:3000/api` |
| **iOS Simulator** | `http://localhost:3000/api` |
| **Physical Device** | `http://<YOUR_LOCAL_IP>:3000/api` |

### First Run

1. **Launch App** → Splash screen appears
2. **Sign In** → Use backend test credentials
3. **Browse** → Matches, Profile, Chat tabs
4. **Edit Profile** → Update your info
5. **Logout** → Return to login

### Hot Reload (Development)

```bash
flutter run
# Then press:
# r = hot reload (fast - keeps app state)
# R = hot restart (slow - resets state)
# q = quit
```

### Debugging

```bash
# Enable debug logs
flutter run -v

# Interactive debugging
flutter attach

# Run tests
flutter test
```

### Build APK (Release)

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-app.apk
```

### Build iOS App (Release)

```bash
flutter build ios --release
# Output: build/ios/iphoneos/Runner.app
```

### Project Structure

```
lib/
├── main.dart               ← App entry point
├── models/                 ← Data classes
├── services/               ← API client, auth state
└── screens/                ← UI screens

pubspec.yaml               ← Dependencies
analysis_options.yaml      ← Linter rules
```

### File Guide

| File | Purpose |
|------|---------|
| `lib/main.dart` | App setup, routing, state management |
| `lib/services/backend_api.dart` | REST API client (update baseUrl here) |
| `lib/services/auth_service.dart` | Login/logout, user state |
| `lib/screens/auth_screen.dart` | Sign in UI |
| `lib/screens/home_screen.dart` | Tab navigation |
| `lib/screens/matches_screen.dart` | Browse users |
| `lib/screens/profile_screen.dart` | View profile |

### Common Issues

**"Failed to connect to backend"**
- Verify backend is running: `curl http://localhost:3000/api/ping`
- Check baseUrl in `backend_api.dart`
- On Android: Use `10.0.2.2:3000` not `localhost:3000`

**"Hot reload not working"**
```bash
flutter clean
flutter pub get
flutter run
```

**"Build fails"**
```bash
flutter clean
flutter pub get
flutter run
```

### Next Steps

1. Test login with backend credentials
2. Edit profile and verify updates
3. Browse matches list
4. Explore chat mockups (in-progress)
5. Check reporting UI (in-progress)

### More Information

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language](https://dart.dev)
- See `flutter/README.md` for detailed setup
- See `../MIGRATION_GUIDE.md` for Android → Flutter comparison

---

**Need help?** Check the error logs with `flutter run -v`
