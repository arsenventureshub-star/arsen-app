# Fantansia - Flutter Frontend

A cross-platform dating/matching app frontend built with Flutter for iOS and Android.

## Features

- **User Authentication**: Email/password login with JWT tokens
- **Profile Management**: View and edit user profiles
- **Browse Matches**: Discover other users
- **Chat System**: Real-time messaging (skeleton)
- **Reporting**: Report inappropriate users
- **Guest Mode**: Browse without signing in

## Requirements

- Flutter 3.0+
- Dart 3.0+
- Android SDK or iOS SDK
- Backend API running (see `../backend/README.md`)

## Setup

### 1. Install Flutter

```bash
# See https://flutter.dev/docs/get-started/install
flutter doctor
```

### 2. Install Dependencies

```bash
cd flutter
flutter pub get
```

### 3. Update Backend URL

Edit `lib/services/backend_api.dart` and update the `baseUrl`:

```dart
static const String baseUrl = 'http://YOUR_BACKEND_URL:3000/api';
```

For local development:
- **Android Emulator**: Use `http://10.0.2.2:3000/api`
- **iOS Simulator**: Use `http://localhost:3000/api`
- **Physical Device**: Use your machine's IP address (e.g., `http://192.168.1.100:3000/api`)

### 4. Run the App

```bash
# Run on Android
flutter run -d android

# Run on iOS
flutter run -d ios

# Run on Web (if enabled)
flutter run -d web
```

## Project Structure

```
lib/
├── main.dart              # App entry point
├── models/
│   ├── user.dart         # User model
│   ├── match.dart        # Match model
│   ├── message.dart      # Message model
│   └── report.dart       # Report model
├── services/
│   ├── auth_service.dart     # Authentication logic
│   └── backend_api.dart      # REST API client
└── screens/
    ├── splash_screen.dart
    ├── auth_screen.dart
    ├── home_screen.dart
    ├── matches_screen.dart
    ├── profile_screen.dart
    ├── edit_profile_screen.dart
    ├── chat_list_screen.dart
    └── guest_screen.dart
```

## API Integration

The app connects to the backend API defined in `backend/server.js`. Key endpoints:

- `POST /api/auth/login` - User login
- `GET /api/users/{id}` - Fetch user profile
- `PUT /api/users/{id}` - Update user profile
- `GET /api/matches?userId={id}` - List potential matches
- `POST /api/matches` - Create a match
- `GET /api/chats/{chatId}/messages` - Fetch chat messages
- `POST /api/chats/{chatId}/messages` - Send message
- `POST /api/reports` - Submit report

## Security Notes

- JWT tokens are stored in `SharedPreferences` (not secure for production)
- For production, use platform-specific secure storage:
  - Android: Android Keystore
  - iOS: Keychain
  - Use the `flutter_secure_storage` package

## Development

### Hot Reload

```bash
flutter run
# Press 'r' to hot reload
# Press 'R' to hot restart
```

### Build Release APK

```bash
flutter build apk --release
```

### Build Release iOS App

```bash
flutter build ios --release
```

## Next Steps

- Integrate Signal protocol for end-to-end encryption
- Add push notifications
- Implement real-time chat with WebSockets
- Add image uploading for profiles
- Implement advanced filtering and search
- Add in-app moderation tools

## License

MIT
