Kotlin Android MVP scaffold for Fantansia (prototype)

What's included:
- Basic Gradle project skeleton (`app` module)
- `MainActivity` with a simple layout
- `AndroidManifest.xml`

Next steps to make this a functional MVP for Fantansia:
1. Open this folder in Android Studio.
2. Install Android SDK (API 34) and Gradle plugin matching `com.android.tools.build:gradle:8.1.0`.
3. The project uses a backend-driven storage approach (REST API). Implement server endpoints for auth, profiles, chat, and reporting.
4. There is no `google-services.json` requirement anymore; remove any cloud-provider configuration files before committing.
5. The project includes Gradle wrapper scripts (`android/gradlew`, `android/gradlew.bat`) and wrapper settings in `android/gradle/wrapper/gradle-wrapper.properties`.
   - If the wrapper JAR is missing, run `gradle wrapper` from a system with Gradle, or download the Gradle wrapper JAR for Gradle 8.3.
6. Use the included Gradle wrapper to build and install the app locally.
7. Implement your server-side auth and verification flows; the app includes a simple email/password auth UI and guest flow as a starting point.
8. This scaffold includes a prototype client-side AES-GCM implementation (`CryptoUtils`) that stores a symmetric key in app preferences — this is NOT production-secure. For production E2EE, integrate `libsignal-protocol-java` or a mature Signal-compatible implementation and follow secure key exchange patterns.
9. The project contains a `SignalManager` skeleton that now uses the local backend API interface. Wire it to your server-side prekey endpoints when available.
10. The chat schema now stores a `serializedMessage` base64 blob for Signal-encrypted transport.
10. New UI flows are included: profile editing, match browsing, chat, and reporting.
11. For strong privacy, integrate a complete Signal protocol session setup and use Android Keystore for long-term key material.
12. Add moderation endpoints: reporting, blocking, and server-side checks.

If you want, I can:
 - Help wire the app to your backend API and finalize auth/chat integration.
