# FINORA — Laporan Pengujian

Tanggal: Jumat, 13 November 2026 (WIB)

## Ringkasan Jujur

| Aktivitas | Status | Hasil aktual |
|---|---|---|
| `flutter pub get` | **Belum dijalankan** | Flutter SDK tidak dapat diunduh di lingkungan pembuatan (akses ke `storage.googleapis.com` & `pub.dev` diblokir). |
| `dart format` | **Belum dijalankan** | Sama seperti di atas. Kode ditulis mengikuti gaya `dart format`, tetapi beberapa baris mungkin dirapikan ulang saat Anda menjalankannya. |
| `flutter analyze` | **Belum dijalankan** | Diganti sementara dengan pemeriksaan statis buatan sendiri (lihat bagian 2). |
| `flutter test` (53 test case) | **Belum dijalankan** | Test sudah ditulis; nilai ekspektasi dihitung ulang secara manual (lihat bagian 3). |
| Uji di emulator / perangkat fisik | **Belum dilakukan** | Aplikasi **belum pernah dijalankan** di Android maupun iOS. |
| Plugin desain Figma | Diuji dengan *mock* Plugin API | Berjalan tanpa error di mock (3.211 node dibuat); belum dijalankan di Figma sungguhan. |

> Laporan ini tidak mengklaim aplikasi sudah lolos analisis atau test. Jalankan perintah di bagian 4 dan perbarui tabel di atas dengan hasil sebenarnya.

## 1. Lingkungan Target

- Flutter **≥ 3.47** (paket `material_ui` membutuhkan versi ini), disarankan *stable* terbaru (3.50).
- Dart SDK ^3.9.
- Dependensi: `material_ui ^1.11.0`, `flutter_riverpod ^3.4.0`, `sqflite ^2.4.2`, `path ^1.9.1`, `crypto ^3.0.6`, `intl ^0.20.2`; dev: `flutter_lints ^6.0.0`, `sqflite_common_ffi ^2.3.6`.

## 2. Pemeriksaan Statis yang Benar-benar Dijalankan

Karena SDK tidak tersedia, dibuat pemeriksa berbasis Python yang membaca **kode sumber resmi** Flutter 3.50 (`packages/flutter`), `material_ui` 1.11, Riverpod 3.5, dan sqflite dari GitHub, lalu memeriksa seluruh 113 file Dart FINORA (lib + test):

| Pemeriksaan | Hasil |
|---|---|
| Semua import relatif menunjuk file yang ada | ✅ 0 kesalahan |
| Import paket hanya dari dependensi yang dideklarasikan | ✅ 0 kesalahan |
| Setiap kelas/provider/fungsi proyek yang dipakai sudah di-import | ✅ 0 kesalahan |
| Import relatif yang tidak terpakai | ✅ 0 peringatan (3 peringatan palsu untuk helper `tx()` sudah diverifikasi manual) |
| Keseimbangan kurung `() [] {}` | ✅ 0 kesalahan |
| **3.145 argumen bernama** pada konstruktor & metode statis (mis. `ThemeData`, `ColorScheme`, `NavigationBarThemeData`, `SegmentedButton.styleFrom`, `ProviderContainer`) cocok dengan parameter di sumber resmi | ✅ 0 kesalahan |
| Nama ikon `Icons.*` ada di `material_ui` | ✅ semua ditemukan |
| Ekstensi (`context.palette`, `BudgetStatusStyle`) di-import di setiap pemakaian | ✅ |
| Simbol `flutter/services.dart` (mis. `TextInputAction`) — impor tidak berlebihan/kurang | ✅ diperiksa manual terhadap daftar re-export |

Batasan: pemeriksa ini **tidak** melakukan type-checking penuh, inferensi generik, maupun lint `flutter_lints`. Kesalahan tipe yang halus masih mungkin muncul pada `flutter analyze`.

Pemeriksaan lain:
- Rasio kontras warna dihitung dengan rumus WCAG 2.1 (lihat `FINORA_UI_UX_GUIDE.md`); warna teks pemasukan diganti ke `#15803D` (5,0:1) karena `#16A34A` hanya 3,3:1.
- Ikon aplikasi & font Inter (TTF dari paket resmi `@fontsource/inter`, lisensi OFL) dihasilkan dan diverifikasi berat font-nya (400/500/600/700).
- File Android/iOS dirender dari template `flutter create` Flutter 3.50 (AGP 9.3.1, Kotlin 2.4.20, Gradle 9.5.0).

## 3. Daftar Test (53 kasus)

| File | Jumlah | Cakupan |
|---|---|---|
| `test/currency_formatter_test.dart` | 9 | Format Rupiah (`Rp5.250.000`, negatif, tanda +), format ringkas (`Rp1,5 jt`), parse, validasi nominal (kosong, nol) |
| `test/date_formatter_test.dart` | 9 | `Jumat, 13 November 2026`, Hari ini/Kemarin, jam `14.05`, sapaan, **awal minggu Senin**, konversi **Asia/Jakarta**, format DB, hari per bulan, validasi tanggal |
| `test/finance_calculator_test.dart` | 10 | **Perhitungan saldo**, filter bulanan, rasio tabungan, seri 6 bulan, total per kategori, **perhitungan anggaran** (aman/hampir habis/terlampaui, ambang), ringkasan anggaran |
| `test/statistics_service_test.dart` | 7 | **Perhitungan statistik** mingguan/bulanan/tahunan, pergeseran periode, kategori terbesar, rata-rata harian, periode kosong |
| `test/transaction_crud_test.dart` | 6 | **Penambahan, pengeditan, penghapusan** + urungkan via Riverpod; Beranda & Statistik ikut berubah; pencarian/filter/pengelompokan; anggaran simpan/ubah/hapus |
| `test/settings_theme_test.dart` | 5 | **Pergantian tema** tersimpan, baca ulang preferensi, nilai bawaan, warna tema, widget test MaterialApp berganti terang→gelap |
| `test/local_storage_test.dart` | 4 | **Penyimpanan data lokal** dengan SQLite sungguhan (`sqflite_common_ffi`, in-memory): kategori bawaan + akun demo + login, CRUD transaksi, upsert anggaran & pengaturan, hapus kategori memindahkan transaksi ke "Lainnya" |
| `test/widgets_test.dart` | 3 | `BalanceCard` (format & sembunyikan saldo), `TransactionItem`, `EmptyState` |

Nilai ekspektasi telah dihitung ulang secara manual satu per satu (contoh: saldo sampel 2.250.000 − 800.000 = 1.450.000; pemakaian anggaran 450.000/400.000 = 112,5% → dibulatkan 113%; rata-rata harian minggu 9–13 Nov = 52.000 / 5 = 10.400). Satu kesalahan ekspektasi ditemukan dan diperbaiki saat peninjauan (kategori terbesar mingguan adalah Makanan 27.000, bukan Transportasi 25.000).

## 4. Cara Menjalankan Validasi

```bash
cd finora
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter test --coverage
flutter run          # uji manual di emulator / perangkat
```

## 5. Checklist Uji Manual (untuk diisi setelah dijalankan)

| Skenario | Hasil |
|---|---|
| Splash → Onboarding → Masuk (instal pertama) | ☐ |
| Masuk dengan akun demo → Beranda berisi data | ☐ |
| Daftar akun baru → Beranda kosong + empty state | ☐ |
| Tambah pengeluaran → saldo, statistik, anggaran berubah | ☐ |
| Validasi: nominal kosong / 0, kategori belum dipilih | ☐ |
| Ubah & hapus transaksi (konfirmasi + Urungkan) | ☐ |
| Pencarian & filter kategori/tanggal | ☐ |
| Anggaran: atur total & kategori, status kuning/merah | ☐ |
| Statistik mingguan/bulanan/tahunan + navigasi periode | ☐ |
| Mode gelap tersimpan setelah aplikasi ditutup | ☐ |
| Kalender mulai hari Senin, berbahasa Indonesia | ☐ |
| Layar kecil (360 dp) & teks diperbesar tanpa overflow | ☐ |
| Keyboard tidak menutupi form | ☐ |
| Build APK rilis | ☐ |

## 6. Risiko yang Diketahui

- Paket `material_ui` relatif baru; jika versi Flutter Anda < 3.47, `pub get` akan gagal — perbarui Flutter.
- `sqflite_common_ffi` membutuhkan SQLite di mesin pengembang untuk `local_storage_test.dart` (otomatis lewat paket `sqlite3` versi terbaru; bila gagal di Linux pasang `libsqlite3-dev`).
- Karena analisis resmi belum dijalankan, mungkin ada peringatan lint/info kecil (mis. format baris) yang perlu dirapikan.
