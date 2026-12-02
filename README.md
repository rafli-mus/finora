# FINORA — Personal Finance Tracker

> **Take Control of Your Money.** · *Kendalikan keuanganmu.*

FINORA adalah aplikasi pencatat keuangan pribadi modern yang dirancang untuk kebutuhan keuangan masyarakat Indonesia: mahasiswa yang mengelola uang saku, pekerja yang mengatur gaji bulanan, dan pelaku usaha kecil yang ingin memisahkan catatan pribadinya. Seluruh antarmuka berbahasa Indonesia, nominal dalam Rupiah (`Rp5.250.000`), dan tanggal mengikuti format Indonesia (`Jumat, 13 November 2026`).

---

## Daftar Isi

1. [Deskripsi FINORA](#1-deskripsi-finora)
2. [Tujuan aplikasi](#2-tujuan-aplikasi)
3. [Teknologi yang digunakan](#3-teknologi-yang-digunakan)
4. [Fitur aplikasi](#4-fitur-aplikasi)
5. [Struktur folder](#5-struktur-folder)
6. [Cara instalasi Flutter](#6-cara-instalasi-flutter)
7. [Cara menjalankan project](#7-cara-menjalankan-project)
8. [Cara menjalankan Android Emulator](#8-cara-menjalankan-android-emulator)
9. [Cara menjalankan aplikasi](#9-cara-menjalankan-aplikasi)
10. [Cara menjalankan testing](#10-cara-menjalankan-testing)
11. [Cara membangun APK](#11-cara-membangun-apk)
12. [Keterangan data demo](#12-keterangan-data-demo)
13. [Catatan pengembangan berikutnya](#13-catatan-pengembangan-berikutnya)

Dokumen pendukung:

| Dokumen | Isi |
|---|---|
| [`FINORA_UI_UX_GUIDE.md`](FINORA_UI_UX_GUIDE.md) | Design system, warna, tipografi, komponen, animasi, aksesibilitas |
| [`FINORA_DATABASE_DOCUMENTATION.md`](FINORA_DATABASE_DOCUMENTATION.md) | Skema SQLite, relasi, alur data, rencana integrasi API |
| [`FINORA_TESTING_REPORT.md`](FINORA_TESTING_REPORT.md) | Daftar pengujian & hasil aktual |
| [`docs/FEATURES.md`](docs/FEATURES.md) | Dokumentasi fitur per halaman |
| [`docs/USER_GUIDE.md`](docs/USER_GUIDE.md) | Panduan penggunaan untuk pengguna |
| [`design/figma-plugin/`](design/figma-plugin/README.md) | Plugin Figma lokal yang membangun design system + 24 layar (terang & gelap) |

---

## 1. Deskripsi FINORA

FINORA membantu pengguna mencatat **pemasukan** dan **pengeluaran**, mengatur **anggaran bulanan**, dan memantau kondisi keuangan lewat **statistik** yang sederhana. Desainnya mengusung gaya *Premium Minimalist Fintech* (Forest Green `#123C32`, Soft Green `#B9D7B0`, Cream `#F7F8F3`) namun kontennya dekat dengan kehidupan sehari-hari di Indonesia: makan di warung, bensin motor, paket internet, bayar UKT, sedekah Jumat, hingga pembayaran QRIS dan dompet digital.

Versi ini berjalan **sepenuhnya offline** dengan penyimpanan lokal SQLite — tanpa backend, tanpa API berbayar, dan tanpa kredensial rahasia.

## 2. Tujuan aplikasi

- Membiasakan pencatatan keuangan harian dalam hitungan detik.
- Memberi gambaran saldo, arus kas, dan porsi pengeluaran per kategori tanpa perlu pengetahuan akuntansi.
- Membantu menahan pengeluaran lewat anggaran per kategori dan peringatan saat anggaran hampir habis.
- Menjadi fondasi kode yang rapi agar mudah dikembangkan menjadi aplikasi sungguhan (sinkronisasi cloud, multi-perangkat, dsb.).

## 3. Teknologi yang digunakan

| Komponen | Teknologi |
|---|---|
| Framework | Flutter (Android & iOS), Dart 3 |
| UI | Material Design 3 via paket resmi [`material_ui`](https://pub.dev/packages/material_ui) |
| State management | [`flutter_riverpod`](https://pub.dev/packages/flutter_riverpod) 3.x (Notifier / AsyncNotifier) |
| Database lokal | SQLite via [`sqflite`](https://pub.dev/packages/sqflite) + `path` |
| Keamanan akun lokal | SHA-256 + salt via [`crypto`](https://pub.dev/packages/crypto) |
| Lokalisasi kalender | `intl` + delegate lokalisasi Material Indonesia (awal minggu Senin) |
| Font | Inter (SIL Open Font License, dibundel di `assets/fonts`) |
| Grafik | `CustomPainter` buatan sendiri (tanpa dependensi grafik eksternal) |
| Pengujian | `flutter_test`, `sqflite_common_ffi` (SQLite di mesin pengembang) |
| Editor | VS Code (konfigurasi `.vscode/launch.json` sudah disediakan) |

> **Catatan versi Flutter.** Sejak Flutter 3.47, pustaka Material dipisahkan dari framework menjadi paket `material_ui` dan `package:flutter/material.dart` ditandai *deprecated*. FINORA sudah memakai `material_ui`, sehingga membutuhkan **Flutter ≥ 3.47** (disarankan versi *stable* terbaru, 3.50 saat dokumen ini ditulis).

## 4. Fitur aplikasi

| Halaman | Ringkasan |
|---|---|
| **Splash** | Animasi logo, lalu otomatis ke Onboarding / Masuk / Beranda sesuai status. |
| **Onboarding** | 3 halaman perkenalan dengan ilustrasi aktivitas keuangan sehari-hari, tombol Lewati. |
| **Masuk & Daftar** | Akun lokal (email + kata sandi ter-hash), pilihan status (Mahasiswa / Pekerja / Pelaku Usaha), tombol **Coba dengan Akun Demo**. |
| **Beranda** | Sapaan sesuai jam WIB, avatar, **Total Saldo** (bisa disembunyikan), selisih & rasio tabungan bulan ini, kartu **Pemasukan** & **Pengeluaran**, banner peringatan anggaran, aksi cepat, grafik arus kas 6 bulan, tips harian, **Transaksi Terbaru**. |
| **Transaksi** | Semua transaksi dikelompokkan per tanggal ("Hari ini", "Kemarin", …), pencarian (catatan/kategori/nominal/metode), filter Pemasukan/Pengeluaran, filter kategori & rentang tanggal, geser untuk hapus + Urungkan. |
| **Tambah / Ubah Transaksi** | Jenis, nominal (format otomatis `1.500.000`), nominal cepat, kategori (bisa tambah kategori baru), tanggal (Hari ini/Kemarin/kalender), **metode pembayaran** (Tunai, Transfer Bank, QRIS, GoPay, OVO, DANA, ShopeePay, Kartu Debit, Kartu Kredit), catatan + saran catatan lokal, validasi lengkap. |
| **Detail Transaksi** | Nominal, kategori, tanggal, metode, catatan, waktu dicatat (WIB); tombol Ubah & Hapus (dengan konfirmasi). |
| **Anggaran** | Pilih bulan, total anggaran bulanan, **Sisa Anggaran**, progress beranimasi, persentase, status Aman/Hampir habis/Terlampaui, batas aman per hari, anggaran per kategori, salin anggaran bulan lalu, info pengeluaran tanpa anggaran. |
| **Statistik** | Filter **Mingguan** (Senin–Minggu) / **Bulanan** / **Tahunan**, navigasi periode, total pemasukan, pengeluaran, saldo bersih & persentase ditabung, grafik batang pemasukan vs pengeluaran, grafik donat per kategori, kategori pengeluaran terbesar, rata-rata pengeluaran harian. |
| **Profil** | Avatar (inisial + warna), nama, email, status, jumlah transaksi, ubah profil, ubah kata sandi, mode gelap, notifikasi, kelola kategori, tentang aplikasi, keluar. |
| **Pengaturan** | Mode gelap (satu sakelar, tersimpan), sembunyikan saldo, peringatan anggaran + ambang 70/80/90%, kelola kategori, isi data demo, hapus semua data, info wilayah (Bahasa Indonesia, IDR, Asia/Jakarta). |

Detail lengkap: [`docs/FEATURES.md`](docs/FEATURES.md).

## 5. Struktur folder

```
finora/
├── android/                 # Proyek Android (Kotlin DSL, dari template flutter create)
├── ios/                     # Proyek iOS (Runner, Swift)
├── assets/
│   ├── fonts/               # Inter Regular/Medium/SemiBold/Bold + lisensi OFL
│   ├── icons/               # Ikon aplikasi (sumber)
│   └── images/              # Logo
├── design/figma-plugin/     # Plugin Figma: generator design system & layar
├── docs/                    # Dokumentasi fitur & panduan pengguna
├── lib/
│   ├── main.dart            # Entry point: buka DB, muat sesi & tema, ProviderScope
│   ├── app.dart             # MaterialApp: tema, lokalisasi Indonesia, router
│   ├── core/
│   │   ├── constants/       # Warna, spacing, teks UI, rute, kategori, ikon, saran catatan
│   │   ├── l10n/            # Lokalisasi Material Indonesia (awal minggu Senin)
│   │   ├── router/          # onGenerateRoute + transisi halaman
│   │   ├── theme/           # ThemeData terang/gelap, tipografi, palet semantik
│   │   └── utils/           # Format Rupiah & tanggal, WIB clock, validator, hash, ID
│   ├── database/            # Skema SQLite, pembuka DB, data demo
│   ├── models/              # Transaksi, kategori, anggaran, profil, pengaturan, ringkasan
│   ├── repositories/        # Kontrak repository (abstrak) …
│   │   └── local/           # … dan implementasi SQLite
│   ├── services/            # Logika murni: kalkulator keuangan, statistik, autentikasi
│   ├── providers/           # State management Riverpod
│   ├── widgets/             # Komponen reusable (BalanceCard, TransactionItem, dst.)
│   │   ├── animations/      # FadeSlideIn, PressableScale
│   │   └── charts/          # Grafik batang & donat beranimasi
│   └── features/            # Halaman per fitur
│       ├── splash/  onboarding/  auth/  shell/
│       ├── dashboard/  transactions/  budget/
│       ├── statistics/  profile/  settings/
├── test/                    # Unit, widget, & storage test
├── analysis_options.yaml
├── pubspec.yaml
├── README.md
├── FINORA_UI_UX_GUIDE.md
├── FINORA_DATABASE_DOCUMENTATION.md
└── FINORA_TESTING_REPORT.md
```

Komponen reusable yang diminta tersedia di `lib/widgets/`:

| Komponen | File |
|---|---|
| Balance Card | `balance_card.dart` |
| Income Card / Expense Card | `summary_card.dart` |
| Transaction Item | `transaction_item.dart` |
| Budget Progress Card | `budget_progress_card.dart` |
| Primary Button | `primary_button.dart` |
| Input Field | `app_input_field.dart` |
| Bottom Navigation | `finora_bottom_nav.dart` |
| Empty State / Loading State / Error State | `states.dart` |

## 6. Cara instalasi Flutter

1. Unduh Flutter SDK versi **stable** terbaru (≥ 3.47) dari <https://docs.flutter.dev/get-started/install> sesuai sistem operasi.
2. Ekstrak, lalu tambahkan folder `flutter/bin` ke `PATH`.
3. Pasang **Android Studio** (untuk Android SDK & emulator). Untuk iOS diperlukan macOS + **Xcode** + CocoaPods.
4. Pasang ekstensi **Flutter** dan **Dart** di VS Code (rekomendasi otomatis muncul dari `.vscode/extensions.json`).
5. Jalankan dan ikuti saran perbaikan dari:
   ```bash
   flutter doctor
   flutter doctor --android-licenses
   ```

## 7. Cara menjalankan project

```bash
# 1. Ekstrak FINORA_FLUTTER_PROJECT.zip lalu masuk ke folder project
cd finora

# 2. Unduh dependensi
flutter pub get

# 3. (Opsional) format & analisis kode
dart format lib test
flutter analyze
```

Buka folder `finora` di VS Code (**File → Open Folder…**).

> Folder `android/` & `ios/` dibuat dari template resmi `flutter create`. Bila versi Flutter Anda berbeda jauh dan muncul error Gradle/Xcode, jalankan `flutter create . --platforms=android,ios` di root project untuk menyegarkan file platform — kode di `lib/` tidak akan tertimpa.

## 8. Cara menjalankan Android Emulator

1. Buka Android Studio → **More Actions → Virtual Device Manager**.
2. **Create Device** → pilih misalnya *Pixel 7* → pilih system image (API 34 atau lebih baru) → **Finish**.
3. Tekan ▶ untuk menyalakan emulator, atau dari terminal:
   ```bash
   flutter emulators                 # daftar emulator
   flutter emulators --launch <id>   # nyalakan emulator
   flutter devices                   # pastikan perangkat terdeteksi
   ```
4. Di VS Code, pilih perangkat lewat status bar kanan bawah atau `Ctrl+Shift+P → Flutter: Select Device`.

## 9. Cara menjalankan aplikasi

```bash
flutter run                 # mode debug di perangkat terpilih
flutter run -d <device_id>  # pilih perangkat tertentu
```

Atau di VS Code tekan **F5** (konfigurasi *FINORA (debug)*).

Alur pertama kali: **Splash → Onboarding → Masuk**. Tekan **Coba dengan Akun Demo** untuk langsung melihat aplikasi berisi data contoh, atau **Daftar** untuk membuat akun kosong.

## 10. Cara menjalankan testing

```bash
flutter test                      # semua test
flutter test test/finance_calculator_test.dart   # satu file
flutter test --coverage           # dengan laporan cakupan (coverage/lcov.info)
```

`test/local_storage_test.dart` menjalankan SQLite sungguhan di komputer Anda lewat `sqflite_common_ffi`. Hasil dan status pengujian ada di [`FINORA_TESTING_REPORT.md`](FINORA_TESTING_REPORT.md).

## 11. Cara membangun APK

```bash
flutter build apk --release              # APK universal
flutter build apk --split-per-abi        # APK lebih kecil per arsitektur
flutter build appbundle                  # .aab untuk Google Play
```

Hasil: `build/app/outputs/flutter-apk/app-release.apk`.

> Build rilis saat ini masih ditandatangani dengan *debug key* (bawaan template). Sebelum rilis ke Play Store, buat keystore sendiri dan atur `signingConfigs` di `android/app/build.gradle.kts` — **jangan** commit keystore/kata sandinya ke repository.

Untuk iOS (macOS): `flutter build ipa` setelah mengatur *Signing & Capabilities* di Xcode.

## 12. Keterangan data demo

- Saat database dibuat pertama kali, FINORA membuat **akun demo**:
  - Nama: **Nadia Putri** (mahasiswi yang juga freelance)
  - Email: `nadia@finora.id` · Kata sandi: `finora123`
- Akun demo berisi transaksi 3 bulan terakhir (relatif terhadap tanggal hari ini, tidak pernah di masa depan), misalnya uang saku bulanan Rp1.500.000, freelance Rp750.000, makan di warung Rp15.000, beli kopi Rp12.000, bensin motor Rp25.000, parkir Rp2.000, paket internet Rp50.000, belanja kebutuhan bulanan Rp350.000, pembayaran UKT Rp1.500.000, serta anggaran bulan berjalan.
- **Data demo hanya contoh**, bukan data keuangan sungguhan. Semua transaksi demo dapat diubah atau dihapus. Menu **Pengaturan → Hapus semua transaksi & anggaran** mengosongkan data akun, dan **Isi data demo** dapat mengisinya kembali.
- Kata sandi demo bukan rahasia; ia hanya untuk mencoba aplikasi secara offline. Akun yang Anda daftarkan sendiri dimulai tanpa data.

## 13. Catatan pengembangan berikutnya

Sudah disiapkan:
- **Repository pattern**: UI & provider hanya bergantung pada kontrak di `lib/repositories/*.dart`. Untuk backend, buat mis. `lib/repositories/remote/api_transaction_repository.dart` yang mengimplementasikan `TransactionRepository`, lalu ganti provider di `lib/providers/core_providers.dart`. Tidak perlu mengubah layar.
- ID berbasis string (bukan auto-increment) sehingga mudah disinkronkan dengan UUID dari server.
- Kolom `created_at` / `updated_at` siap dipakai untuk sinkronisasi.

Belum termasuk di versi ini (didokumentasikan dengan jujur):
- **Foto profil dari galeri/kamera** — avatar saat ini berupa inisial dengan pilihan warna. Rencana: `image_picker` + simpan path lokal.
- **Notifikasi push/terjadwal** — "Notifikasi" saat ini berupa peringatan di dalam aplikasi (snackbar saat mencatat pengeluaran & banner Beranda). Rencana: `flutter_local_notifications` untuk pengingat harian.
- **Sinkronisasi cloud & login server** — autentikasi masih lokal di perangkat.
- **Ekspor data** (CSV/PDF), transaksi berulang (gaji/kos bulanan), multi-dompet, multi-bahasa.
- Pengujian integrasi end-to-end (`integration_test`) di perangkat sungguhan.

---

Lisensi font Inter: SIL Open Font License 1.1 (`assets/fonts/OFL.txt`).
