$ErrorActionPreference = "Stop"

Write-Host "[1/5] Flutter version"
flutter --version

Write-Host "[2/5] Flutter doctor"
flutter doctor

Write-Host "[3/5] Clean"
flutter clean

Write-Host "[4/5] Get dependencies"
flutter pub get

Write-Host "[5/5] Build release APK"
flutter build apk --release

Write-Host "Done. APK: build/app/outputs/flutter-apk/app-release.apk"
