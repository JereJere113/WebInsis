# Aplikasi Informasi Beasiswa

Aplikasi mobile/web untuk menampilkan dan mengelola informasi beasiswa untuk mahasiswa, dibuat dengan Flutter.

## 📋 Cara Pakai

File ZIP ini berisi folder `lib/` dan `pubspec.yaml` yang sudah siap pakai. Ikuti langkah berikut:

### Langkah 1: Backup project lama (opsional)

Kalau kamu mau simpan project lama, rename folder lamanya dulu.

### Langkah 2: Replace File

1. Buka folder project Flutter kamu (misalnya `D:\File Download\Kuliah\PEMWEB\insis`)
2. **Hapus** folder `lib/` lama
3. **Hapus** file `pubspec.yaml` lama
4. **Copy** folder `lib/` dari ZIP ini ke folder project
5. **Copy** file `pubspec.yaml` dari ZIP ini ke folder project

### Langkah 3: Install Dependencies

Buka terminal di folder project, jalankan:

```bash
flutter clean
flutter pub get
```

### Langkah 4: Jalankan di Chrome

```bash
flutter run -d chrome
```

## 🔐 Akun Default

**Admin:**
- Email: `admin@gmail.com`
- Password: `admin123`

**User:**
Daftar akun baru lewat halaman Register.

## 📁 Struktur Folder

```
lib/
├── main.dart
├── models/
│   ├── user_model.dart
│   └── beasiswa_model.dart
├── database/
│   └── database_helper.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── user/
│   │   ├── user_dashboard.dart
│   │   ├── detail_beasiswa_user.dart
│   │   └── profil_user.dart
│   └── admin/
│       ├── admin_dashboard.dart
│       ├── tambah_beasiswa.dart
│       └── detail_beasiswa_admin.dart
├── widgets/
│   ├── custom_button.dart
│   └── beasiswa_card.dart
└── utils/
    ├── constants.dart
    └── session_manager.dart
```

## ✨ Fitur

### User
- Login & Register
- Lihat daftar beasiswa
- Cari/search beasiswa
- Lihat detail beasiswa (deskripsi, persyaratan, format surat)
- Salin format surat
- Profil & logout

### Admin
- Login dengan akun default
- Lihat statistik (total, buka, tutup)
- Tambah beasiswa baru
- Hapus beasiswa
- Lihat detail beasiswa
- Logout

## 🛠️ Teknologi

- **Flutter** — Framework UI
- **Sembast** — Database NoSQL ringan (support web & mobile)
- **SharedPreferences** — Penyimpanan sesi login
