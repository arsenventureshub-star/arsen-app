# App Icon Setup Guide

## Step 1: Prepare Your Logo Image

You need to provide **one high-quality image** that will be converted to all required sizes for iOS and Android.

### Image Requirements

- **Format**: PNG (recommended) or JPG
- **Size**: 1024×1024 pixels (minimum)
- **Best**: 1024×1024 or larger with transparent background (for PNG)
- **Safety Zone**: Keep logo in center 80% of image (outer 10% will be cropped on some devices)
- **No Rounded Corners**: System will handle rounding automatically

### Image Tips

- Use a PNG with **transparent background** for best results
- Keep it simple and recognizable at small sizes (48×48 to 192×192)
- Avoid thin lines that may disappear at small sizes
- The logo will appear as a circle or rounded square on phones

## Step 2: Place the Logo Image

### Option A: Using CLI (Easiest)

1. Save your logo as `app_icon.png` (1024×1024)
2. Place it in: `flutter/assets/logo/app_icon.png`
3. Create the directories if they don't exist:

```bash
mkdir -p assets/logo
# Then copy your app_icon.png to this folder
```

### Option B: Using File Explorer

1. In VS Code, create a folder: `flutter/assets/logo/`
2. Upload your `app_icon.png` to this folder

## Step 3: Generate App Icons

Run the launcher icons command to generate all platform-specific icons:

```bash
cd flutter

# Get the latest flutter_launcher_icons package
flutter pub get

# Generate icons for all platforms
flutter pub run flutter_launcher_icons
```

**Expected Output:**
```
✓ Successfully generated launcher icons
```

## Step 4: Verify Installation

### Android
- Icons are generated at: `android/app/src/main/res/mipmap-*/ic_launcher.png`
- Check the `android/app/src/main/AndroidManifest.xml` uses the icon

### iOS
- Icons are generated at: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Check the `ios/Runner/Info.plist` references the icon

## Step 5: Test

### On Android Emulator/Device
```bash
flutter run -d android
```
- The icon appears on your phone's home screen
- Tap to launch the app

### On iOS Simulator/Device
```bash
flutter run -d ios
```
- The icon appears on your phone's home screen
- Tap to launch the app

## Advanced: Adaptive Icons (Android 8.0+)

For modern Android, you can use **adaptive icons** with a background and foreground layer.

### Create Foreground Image

1. Save your logo as `app_icon_foreground.png`
2. Place it at: `flutter/assets/logo/app_icon_foreground.png`
3. Should be 1024×1024 with transparent background

### Update Configuration

The `flutter_launcher_icons.yaml` already includes adaptive icon support:

```yaml
android:
  adaptive_icon_background: "#ffffff"
  adaptive_icon_foreground: "assets/logo/app_icon_foreground.png"
```

Change the background color to match your brand.

## Regenerate Icons

After changing the logo, regenerate:

```bash
flutter pub run flutter_launcher_icons
```

## File Locations After Generation

### Android
```
android/app/src/main/res/
├── mipmap-hdpi/ic_launcher.png
├── mipmap-mdpi/ic_launcher.png
├── mipmap-xhdpi/ic_launcher.png
├── mipmap-xxhdpi/ic_launcher.png
└── mipmap-xxxhdpi/ic_launcher.png
```

### iOS
```
ios/Runner/Assets.xcassets/AppIcon.appiconset/
├── Icon-App-20x20@1x.png
├── Icon-App-20x20@2x.png
├── Icon-App-20x20@3x.png
├── Icon-App-29x29@1x.png
├── Icon-App-29x29@2x.png
├── Icon-App-29x29@3x.png
├── Icon-App-40x40@1x.png
├── Icon-App-40x40@2x.png
├── Icon-App-40x40@3x.png
├── Icon-App-60x60@2x.png
├── Icon-App-60x60@3x.png
├── Icon-App-76x76@1x.png
├── Icon-App-76x76@2x.png
├── Icon-App-83.5x83.5@2x.png
├── Icon-App-1024x1024@1x.png
└── Contents.json
```

## Troubleshooting

### "Icon file not found"

```
Error: Icon file not found at assets/logo/app_icon.png
```

**Solution:**
- Check file path: `flutter/assets/logo/app_icon.png`
- Ensure pubspec.yaml has assets section (already included)
- Run: `flutter pub get`

### Icons Not Updating

```bash
# Clean and regenerate
flutter clean
flutter pub get
flutter pub run flutter_launcher_icons
flutter run
```

### Different Icon on Android vs iOS

- Android uses: `image_path_android`
- iOS uses: `image_path_ios`
- Update `flutter_launcher_icons.yaml` separately if needed

## Color Choices

Update the adaptive icon background color in `flutter_launcher_icons.yaml`:

```yaml
android:
  adaptive_icon_background: "#E91E63"  # Pink
  # Or any hex color:
  # "#FF6B6B" (Red)
  # "#4ECDC4" (Teal)
  # "#FFE66D" (Yellow)
```

## Example: Complete Setup

1. **Prepare image**: `my_logo.png` (1024×1024)
2. **Create folder**: `flutter/assets/logo/`
3. **Copy image**: `flutter/assets/logo/app_icon.png`
4. **Run command**:
   ```bash
   cd flutter
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```
5. **Test**:
   ```bash
   flutter run
   ```

## Reference

- [Flutter Launcher Icons Package](https://pub.dev/packages/flutter_launcher_icons)
- [Android App Icon Design](https://developer.android.com/guide/practices/ui_guidelines/icon_design_launcher)
- [iOS App Icon Design](https://developer.apple.com/design/human-interface-guidelines/ios/icons-and-images/app-icons/)
