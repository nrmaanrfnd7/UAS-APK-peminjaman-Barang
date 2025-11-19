# ⚡ Quick Start Guide

Panduan cepat untuk menjalankan aplikasi dalam 5 menit!

## 🎯 3 Langkah Cepat

### 1️⃣ Install Dependencies
```bash
cd flutter_app
flutter pub get
```

### 2️⃣ Start Emulator
```bash
# Lihat daftar emulator
flutter emulators

# Start emulator (atau buka dari Android Studio)
flutter emulators --launch Pixel_5_API_30
```

### 3️⃣ Run App
```bash
flutter run
```

Selesai! 🎉 Aplikasi akan berjalan di emulator.

## 📱 Alternatif: Run on Physical Device

### Android
1. Enable USB Debugging di phone Settings → Developer Options
2. Connect phone via USB
3. Accept USB debugging prompt
4. Run: `flutter run`

### iOS (Mac only)
1. Connect iPhone via USB
2. Trust computer on iPhone
3. Run: `flutter run`

## 🔥 Development Workflow

```bash
flutter run              # Start app
# Press 'r' for hot reload
# Press 'R' for hot restart
# Press 'q' to quit
```

## 🛠️ Build APK

```bash
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

Install ke phone:
```bash
flutter install
```

## 📂 File Penting

| File | Deskripsi |
|------|-----------|
| `lib/main.dart` | Entry point & routing |
| `lib/screens/` | Semua halaman UI |
| `lib/models/` | Data models |
| `pubspec.yaml` | Dependencies & assets |

## 🎨 Customize

### Ganti Warna Theme
Edit `lib/main.dart` di bagian `ThemeData`:
```dart
theme: ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFFFDB813), // Ganti warna ini
  ),
  // ...
)
```

### Edit Data Sample
Edit `lib/models/product.dart` atau `lib/models/borrower.dart`

### Edit Screens
Edit files di `lib/screens/` untuk mengubah UI

## ⚠️ Common Issues

### Issue: Flutter not found
```bash
# Windows
where flutter

# Mac/Linux
which flutter

# Jika tidak ada, install Flutter SDK
```

### Issue: No devices connected
- Start Android emulator dari Android Studio
- Atau connect physical device

### Issue: Build failed
```bash
flutter clean
flutter pub get
flutter run
```

## 📚 Learn More

- Full setup: Lihat `SETUP_GUIDE.md`
- Documentation: Lihat `README.md`
- Flutter docs: https://flutter.dev/docs

## 🎓 Flutter Basics

### Widget Tree
```dart
MaterialApp
  └─ Scaffold
      ├─ AppBar
      └─ Body
          └─ Column
              ├─ Text
              ├─ Button
              └─ ListView
```

### Hot Reload
Ubah kode → Save → Otomatis reload (tanpa restart app)

### State Management
- `StatelessWidget` - tidak berubah
- `StatefulWidget` - bisa berubah dengan `setState()`

## 🚀 Next Steps

1. ✅ Run aplikasi
2. ✅ Explore semua screens
3. ✅ Test form validation
4. ✅ Coba hot reload
5. ✅ Build APK
6. 📖 Baca dokumentasi lengkap
7. 🎨 Customize design
8. 🔗 Integrate dengan backend

---

**Need Help?** Check `SETUP_GUIDE.md` untuk troubleshooting lengkap!
