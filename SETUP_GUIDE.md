# 🚀 Setup Guide - Flutter Sistem Peminjaman

Panduan lengkap untuk setup dan menjalankan aplikasi Flutter.

## 📋 Prerequisites

Sebelum memulai, pastikan Anda sudah install:

1. **Flutter SDK**
   - Download dari: https://flutter.dev/docs/get-started/install
   - Minimal version: Flutter 3.0.0
   - Jalankan `flutter doctor` untuk cek instalasi

2. **IDE (pilih salah satu)**
   - Android Studio (recommended)
   - Visual Studio Code dengan Flutter extension
   - IntelliJ IDEA

3. **Platform Tools**
   - Untuk Android: Android SDK & Emulator
   - Untuk iOS: Xcode (Mac only)

## 🔧 Setup Steps

### 1. Check Flutter Installation

```bash
flutter doctor
```

Pastikan semua checklist hijau (✓). Jika ada yang merah, ikuti instruksi untuk memperbaikinya.

### 2. Clone/Extract Project

```bash
cd "d:\PERKULIAHAN\S 7\Mobile programing\Nr\flutter_app"
```

### 3. Install Dependencies

```bash
flutter pub get
```

Command ini akan download semua package yang diperlukan dari pubspec.yaml.

### 4. Setup Emulator (Android)

**Option A: Menggunakan Android Studio**
1. Buka Android Studio
2. Tools → AVD Manager
3. Create Virtual Device
4. Pilih device model (contoh: Pixel 5)
5. Download system image (Android 11+)
6. Finish dan start emulator

**Option B: Command Line**
```bash
flutter emulators
flutter emulators --launch <emulator_id>
```

### 5. Check Connected Devices

```bash
flutter devices
```

Pastikan emulator atau physical device terdeteksi.

### 6. Run Application

```bash
flutter run
```

Atau dari IDE:
- VS Code: Press F5
- Android Studio: Click Run button (▶)

## 📱 Build APK

### Debug APK
```bash
flutter build apk --debug
```
Output: `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### Split APK per ABI (smaller size)
```bash
flutter build apk --split-per-abi
```

## 🍎 Build iOS (Mac Only)

### Debug Build
```bash
flutter build ios --debug
```

### Release Build
```bash
flutter build ios --release
```

## 🌐 Run on Web

```bash
flutter run -d chrome
```

Atau build untuk production:
```bash
flutter build web
```

## 🔥 Hot Reload & Hot Restart

Saat aplikasi running:
- `r` - Hot reload (reload code tanpa restart app)
- `R` - Hot restart (restart app sepenuhnya)
- `q` - Quit

## 🐛 Troubleshooting

### Issue: Flutter command not found
**Solution:**
```bash
# Windows
setx PATH "%PATH%;C:\flutter\bin"

# Mac/Linux
export PATH="$PATH:$HOME/flutter/bin"
```

### Issue: Gradle build failed
**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Issue: Package not found
**Solution:**
```bash
flutter clean
flutter pub get
flutter pub cache repair
```

### Issue: iOS build failed
**Solution:**
```bash
cd ios
pod deintegrate
pod install
cd ..
flutter clean
flutter run
```

### Issue: Emulator slow
**Solution:**
- Enable Hardware Acceleration (HAXM for Intel, Hyper-V for AMD)
- Increase emulator RAM & storage
- Use physical device instead

## 📊 Useful Commands

```bash
# Check Flutter version
flutter --version

# Upgrade Flutter
flutter upgrade

# Check for updates
flutter doctor

# Clean build files
flutter clean

# Analyze code
flutter analyze

# Format code
flutter format lib/

# Run tests
flutter test

# Check outdated packages
flutter pub outdated

# Upgrade packages
flutter pub upgrade
```

## 🎨 Development Tips

### Hot Reload Best Practices
- Hot reload works best with UI changes
- For logic changes, use hot restart
- Stateful widgets reload better than stateless

### Performance Tips
- Use `const` constructors where possible
- Avoid rebuilding entire widget tree
- Use `ListView.builder` for long lists
- Profile app with `flutter run --profile`

### Debugging
- Use `print()` statements
- Use debugger breakpoints in IDE
- Use Flutter DevTools: `flutter pub global activate devtools`

## 📦 Project Structure

```
flutter_app/
├── lib/
│   ├── main.dart           # Entry point
│   ├── models/             # Data models
│   └── screens/            # UI screens
├── android/                # Android native code
├── ios/                    # iOS native code
├── web/                    # Web support files
├── test/                   # Unit tests
├── pubspec.yaml            # Dependencies
└── README.md               # Documentation
```

## 🚀 Next Steps

1. **Customize the app**
   - Edit screens in `lib/screens/`
   - Modify models in `lib/models/`
   - Change colors in `lib/main.dart` theme

2. **Add backend integration**
   - Install http package: `flutter pub add http`
   - Create API service class
   - Replace mock data with API calls

3. **Add more features**
   - Local database (sqflite)
   - Image upload (image_picker)
   - Push notifications (firebase_messaging)
   - Analytics (firebase_analytics)

## 📞 Support

Jika ada masalah:
1. Check Flutter documentation: https://flutter.dev/docs
2. Search Stack Overflow: https://stackoverflow.com/questions/tagged/flutter
3. Ask Flutter community: https://flutter.dev/community

## ✅ Checklist Sebelum Deploy

- [ ] Test on multiple devices/emulators
- [ ] Fix all analyzer warnings
- [ ] Test form validations
- [ ] Test navigation flow
- [ ] Check network image loading
- [ ] Test date picker
- [ ] Test search functionality
- [ ] Build release APK successfully
- [ ] Test release build on physical device
- [ ] Update app icon & splash screen
- [ ] Update app name in AndroidManifest.xml
- [ ] Set proper permissions

---

**Happy Coding! 🎉**
