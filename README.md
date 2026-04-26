# GlobiLive

Flutter app configured to run with Flutter 3.41.6 and Android SDK 36.x.

## Environment (verified)

- Flutter: 3.41.6 (stable)
- Dart: bundled with Flutter 3.41.6
- Android SDK: 36.x
- Windows: 11+

## Important About Flutter Doctor on Windows

If `flutter doctor` shows Visual Studio missing, that only blocks **Windows desktop app** builds.

- Android and web development will still work.
- Install Visual Studio only if you want `flutter run -d windows`.

## First Run (Windows)

1. Open terminal in project root.
2. Run:

```powershell
flutter clean
flutter pub get
flutter doctor -v
```

3. Run on Android device/emulator:

```powershell
flutter run -d android
```

4. Or run on Chrome:

```powershell
flutter run -d chrome
```

## Build Release APK

```powershell
flutter build apk --release
```

Output:

- `build/app/outputs/flutter-apk/app-release.apk`

## R8/Minify Behavior

Release minification is off by default for compatibility with current plugin versions.

- Default (recommended for now):

```powershell
flutter build apk --release
```

- Enable R8 explicitly (advanced):

```powershell
flutter build apk --release -PenableR8=true
```

## One-Command Windows Setup Script

Use:

```powershell
powershell -ExecutionPolicy Bypass -File tools/windows_setup.ps1
```

## Notes

- `android/local.properties` is machine-local and should not be shared across systems.
- If Android Studio updates SDK/build-tools, rerun `flutter doctor -v` and `flutter pub get`.
