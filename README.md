# 📱 Sistem Peminjaman - Flutter App

Aplikasi mobile Flutter untuk mengelola peminjaman barang seperti buku dan peralatan sekolah/kantor. Dikonversi dari aplikasi React web dengan design dan fungsi lengkap.

## ✨ Fitur Utama

- 🏠 **Home Screen**: Halaman utama dengan greeting, search bar, dan navigasi menu
- 📦 **Products Screen**: Grid view produk dengan loading state dan animasi
- ➕ **Add Data Screen**: Form tambah barang dengan validasi lengkap
- 📝 **Borrow Form Screen**: Form peminjaman dengan date picker dan validasi
- 👥 **Borrower List Screen**: Daftar peminjam dengan fitur search real-time
- ✅ **Form Validation**: Validasi lengkap pada semua input field
- 🎨 **Modern UI**: Design modern dengan Material Design 3
- ⚡ **Smooth Animations**: Fade in, scale, dan slide animations
- 📱 **Responsive**: Optimal untuk berbagai ukuran layar Android & iOS

## 🚀 Teknologi

- **Flutter 3.0+** - Framework UI cross-platform
- **Material Design 3** - Design system modern
- **Intl Package** - Format tanggal Indonesia
- **Dart** - Programming language

## 📦 Instalasi

### Prerequisites
- Flutter SDK 3.0 atau lebih baru
- Dart SDK
- Android Studio / VS Code
- Emulator Android atau iOS Simulator

### Langkah Instalasi

1. **Clone atau extract project**
   ```bash
   cd flutter_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run pada emulator/device**
   ```bash
   flutter run
   ```

4. **Build APK untuk Android**
   ```bash
   flutter build apk --release
   ```

5. **Build iOS (Mac only)**
   ```bash
   flutter build ios --release
   ```

## 🏗️ Struktur Project

```
flutter_app/
├── lib/
│   ├── main.dart                      # Entry point & routing
│   ├── models/
│   │   ├── product.dart               # Model Product
│   │   └── borrower.dart              # Model Borrower
│   └── screens/
│       ├── home_screen.dart           # Home page
│       ├── products_screen.dart       # Daftar produk
│       ├── add_data_screen.dart       # Form tambah data
│       ├── borrow_form_screen.dart    # Form peminjaman
│       └── borrower_list_screen.dart  # Daftar peminjam
├── pubspec.yaml                       # Dependencies & assets
└── README.md
```

## 📱 Screens & Fitur Detail

### 1. Home Screen (`/`)
- Greeting section dengan avatar
- Search bar untuk mencari barang
- 4 navigation buttons dengan animasi scale
- Gradient header dengan shadow
- Smooth fade-in animation

### 2. Products Screen (`/products`)
- Grid layout 2 kolom untuk produk
- Network image loading dengan error handling
- Placeholder untuk produk tanpa gambar
- Loading spinner dengan delay
- Staggered animation untuk cards
- Tombol Tambah Data di bawah
- Badge kategori produk

### 3. Add Data Screen (`/add-data`)
- Form dengan 5 fields:
  - **Nama Barang**: TextFormField (min 3 karakter)
  - **Kategori**: DropdownButton (Buku, Alat, Elektronik, Lainnya)
  - **Stok**: Number input (min 0)
  - **Kondisi**: DropdownButton (Baik, Rusak Ringan, Rusak Berat)
  - **Deskripsi**: TextArea (min 10 karakter)
- Real-time validation dengan error messages
- Loading state saat submit
- Success snackbar notification
- Auto navigate ke Products setelah submit

### 4. Borrow Form Screen (`/borrow-form`)
- Preview gambar barang di atas form
- Form dengan 5 fields:
  - **Peminjam**: TextFormField (min 3 karakter)
  - **Barang Dipinjam**: TextFormField
  - **Jumlah**: Number input (min 1)
  - **Tanggal Pinjam**: Date picker
  - **Tanggal Kembali**: Date picker (harus > tanggal pinjam)
- Custom date picker dengan tema brand
- Validasi tanggal kembali > tanggal pinjam
- Loading state dan snackbar
- Navigate ke Borrower List setelah submit

### 5. Borrower List Screen (`/borrower-list`)
- Search bar dengan filter real-time
- Filter berdasarkan nama peminjam atau barang
- Card list dengan avatar/placeholder
- Status badge (Aktif/Selesai) dengan icon
- Info lengkap: nama, barang, tanggal pinjam & kembali
- Loading spinner
- Empty state jika tidak ada hasil
- Staggered animation untuk cards

## ✅ Validasi Form

### Add Data Screen:
- ✓ Nama Barang: wajib, minimal 3 karakter
- ✓ Kategori: wajib, pilih dari dropdown
- ✓ Stok: wajib, angka non-negatif
- ✓ Kondisi: wajib, pilih dari dropdown
- ✓ Deskripsi: wajib, minimal 10 karakter

### Borrow Form Screen:
- ✓ Peminjam: wajib, minimal 3 karakter
- ✓ Barang Dipinjam: wajib
- ✓ Jumlah: wajib, minimal 1
- ✓ Tanggal Pinjam: wajib
- ✓ Tanggal Kembali: wajib, harus setelah tanggal pinjam

## 🎨 Design Features

- **Color Scheme**: 
  - Primary: `#FDB813` (Yellow/Gold)
  - Secondary: `#FDC02F`
  - Gradients untuk header dan accents
  
- **Typography**: 
  - Font: Literata (custom font)
  - Various weights: Regular (400), Bold (700)

- **Animations**:
  - Fade in animations untuk screens
  - Scale animations untuk buttons & cards
  - Staggered animations dengan delay
  - Loading spinners

- **Components**:
  - Rounded corners (12-30px)
  - Soft shadows dengan opacity
  - Gradient backgrounds
  - Custom input decorations
  - Material Design 3 components

## 📱 Platform Support

- ✅ **Android** (API 21+)
- ✅ **iOS** (iOS 11.0+)
- ✅ **Web** (dengan minor adjustments)

## 🎯 Best Practices

- ✅ Clean code structure dengan separation of concerns
- ✅ Reusable models untuk data
- ✅ Proper state management dengan StatefulWidget
- ✅ Form validation dengan real-time feedback
- ✅ Loading states untuk better UX
- ✅ Error handling pada network images
- ✅ Responsive layout
- ✅ Material Design 3 guidelines
- ✅ Proper disposal of controllers
- ✅ Async operations dengan Future

## 🔧 Development

### Run in debug mode
```bash
flutter run
```

### Run with hot reload
- Press `r` untuk hot reload
- Press `R` untuk hot restart

### Analyze code
```bash
flutter analyze
```

### Format code
```bash
flutter format lib/
```

## 📝 Catatan Developer

- **Data Management**: Saat ini menggunakan mock data static. Untuk production, integrasikan dengan backend API (REST/GraphQL)
- **State Management**: Menggunakan StatefulWidget. Untuk aplikasi lebih besar, pertimbangkan Provider, Riverpod, atau Bloc
- **Persistence**: Tambahkan local storage dengan SharedPreferences atau Hive untuk offline support
- **Authentication**: Implementasi login/register jika diperlukan
- **Database**: Integrasikan dengan Firebase Firestore atau backend API
- **Push Notifications**: Untuk reminder pengembalian barang
- **Localization**: Sudah support bahasa Indonesia, bisa ditambah multi-language

## 🚀 Fitur Masa Depan

- [ ] Backend integration (REST API)
- [ ] User authentication & authorization
- [ ] Local database dengan SQLite/Hive
- [ ] Barcode scanner untuk input barang
- [ ] Push notifications untuk reminder
- [ ] Export data ke PDF/Excel
- [ ] Dark mode support
- [ ] Offline mode dengan sync
- [ ] Image upload untuk produk
- [ ] QR code untuk peminjaman
- [ ] Analytics dashboard
- [ ] Multi-language support

## 🤝 Perbandingan dengan React Version

| Feature | React Web | Flutter Mobile |
|---------|-----------|----------------|
| Navigation | React Router | Named Routes |
| State | useState Hook | StatefulWidget |
| Styling | CSS Files | Inline Styles/Themes |
| Forms | Controlled Components | TextEditingController |
| Animations | CSS Transitions | Flutter Animations |
| Date Picker | HTML5 Date Input | showDatePicker |
| Platform | Web Browser | Android/iOS/Web |

## 📄 License

MIT License - bebas digunakan untuk project pribadi maupun komersial.

## 👨‍💻 Author

Converted from React to Flutter with ❤️

## 🎉 Screenshots

_Note: Jalankan aplikasi untuk melihat UI yang beautiful!_

---

**Happy Coding! 🚀**

Untuk pertanyaan atau issue, silakan buat issue di repository.
