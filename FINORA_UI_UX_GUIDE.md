# FINORA — Panduan UI/UX & Design System

Gaya: **Premium Minimalist Fintech** yang terasa **lokal Indonesia** — elegan dan tenang, tetapi kontennya akrab: warung, motor, QRIS, uang saku, UKT, sedekah.

Semua token di dokumen ini diimplementasikan di kode, sehingga desain dan kode tidak "berselisih":

| Token | File |
|---|---|
| Warna | `lib/core/constants/app_colors.dart`, `lib/core/theme/app_palette.dart` |
| Tipografi | `lib/core/theme/app_text_styles.dart` |
| Spacing, radius, durasi | `lib/core/constants/app_spacing.dart` |
| Tema komponen (M3) | `lib/core/theme/app_theme.dart` |
| Teks antarmuka | `lib/core/constants/app_strings.dart` |

---

## 1. Prinsip

1. **Tenang & jelas** — satu warna utama (Forest Green), banyak ruang kosong, hierarki dari ukuran & ketebalan huruf, bukan dari banyak warna.
2. **Angka adalah pahlawan** — nominal besar, tebal, memakai *tabular figures* agar digit sejajar.
3. **Bahasa sehari-hari** — "Pemasukan", "Pengeluaran", "Sisa Anggaran", "Hari ini", "Kemarin"; hindari istilah akuntansi.
4. **Lokal tanpa ramai** — konteks Indonesia hadir lewat konten (kategori, contoh, metode bayar, tips), bukan lewat ornamen berlebihan.
5. **Selalu ada keadaan** — setiap daftar punya *empty state*, *loading state* (skeleton), dan *error state* dengan tombol coba lagi.

## 2. Warna

### Brand

| Nama | Hex | Pemakaian |
|---|---|---|
| Forest Green (Primary) | `#123C32` | Tombol utama, kartu saldo, ikon aktif, FAB |
| Soft Green (Secondary) | `#B9D7B0` | Aksen di atas hijau tua, batang pengeluaran grafik, logo |
| Cream (Background) | `#F7F8F3` | Latar halaman mode terang |
| Surface | `#FFFFFF` | Kartu, sheet, dialog |
| Text | `#202A26` | Teks utama |

### Status

| Nama | Hex | Lembut (latar) | Pemakaian |
|---|---|---|---|
| Success | `#16A34A` | `#E3F5E9` | Nominal pemasukan, anggaran aman |
| Warning | `#F59E0B` | `#FEF3DC` | Anggaran hampir habis |
| Error | `#DC2626` | `#FDE4E4` | Anggaran terlampaui, aksi hapus |

### Turunan

| Nama | Terang | Gelap |
|---|---|---|
| Text muted | `#66736D` | `#9DAAA4` |
| Border tipis | `#E3E7DE` | `#2E3A36` |
| Brand soft (latar ikon/chip) | `#E6EFE3` | `#1F3A31` |

### Mode Gelap

| Peran | Nilai |
|---|---|
| Background | `#0F1513` (hijau sangat gelap, nyaman di mata) |
| Surface (charcoal) | `#1A2220` |
| Surface tinggi | `#232D2A` |
| Teks | `#E9EEEA` |
| Primary | `#8FC7A7` untuk elemen interaktif (kontras cukup di atas charcoal); kartu saldo tetap memakai **Forest Green `#123C32`** agar identitas konsisten |

Pergantian tema memakai **satu sakelar** "Mode gelap" (Profil & Pengaturan memakai provider yang sama). Pilihan disimpan di tabel `settings` dan dibaca sebelum frame pertama, jadi tidak ada kedipan tema saat aplikasi dibuka.

## 3. Tipografi — Inter

Font Inter dibundel lokal (`assets/fonts`, weight 400/500/600/700), sehingga tampilan sama di semua perangkat dan tidak butuh internet.

| Gaya | Ukuran / Weight | Contoh pemakaian |
|---|---|---|
| displaySmall | 28 / Bold | Nominal Total Saldo, Sisa Anggaran |
| headlineMedium | 22 / Bold | Judul onboarding & auth, input nominal |
| titleLarge | 18 / SemiBold | Judul AppBar, nama pengguna |
| titleMedium | 16 / SemiBold | Judul bagian |
| titleSmall | 14 / SemiBold | Judul item daftar, nominal item |
| bodyLarge / bodyMedium | 16 / 14 Regular | Teks isi |
| bodySmall | 12 Regular, warna muted | Caption, subjudul |
| labelMedium / labelSmall | 13 / 11 Medium | Label form, legenda grafik |

Nominal memakai `FontFeature.tabularFigures()`. Ukuran teks mengikuti pengaturan aksesibilitas perangkat, dibatasi 0,85×–1,3× agar layout tetap utuh.

## 4. Spacing, Radius, Elevasi

- **Spacing** kelipatan 4: `4, 8, 12, 16, 20, 24, 32, 48`. Padding horizontal halaman **20**.
- **Radius**: `10` (kecil), `14` (input, tombol, ikon kategori), `20` (kartu), `28` (kartu saldo & bottom sheet), pill untuk chip.
- **Elevasi**: kartu memakai **border tipis 1px** tanpa bayangan; bayangan halus hanya pada kartu saldo (hijau 18% blur 24) dan gelembung ilustrasi.
- **Area sentuh** minimal 48×48 dp; tombol utama tinggi 54 dp.

## 5. Komponen

| Komponen | Deskripsi |
|---|---|
| `BalanceCard` | Gradasi Forest Green, nominal besar, tombol mata (sembunyikan saldo), dua mini-stat: selisih bulan ini & rasio tabungan. Ornamen lingkaran Soft Green transparan. |
| `IncomeCard` / `ExpenseCard` | Kartu putih ber-border, ikon dalam kotak lembut hijau/merah, nominal tebal, caption bulan. |
| `TransactionItem` | Ikon kategori (kotak 44, warna kategori 12%), judul = catatan (atau nama kategori), subjudul "Kategori • Metode", nominal bertanda (hijau untuk pemasukan). |
| `BudgetProgressCard` | Ikon, "RpX dari RpY", persentase berwarna status, progress bar beranimasi, lencana status, "Sisa"/"Lebih". |
| `PrimaryButton` | Filled/outlined/danger, status loading (spinner), animasi tekan (skala 0,97). |
| `AppInputField` | Label selalu terlihat di atas field (lebih jelas daripada label mengambang), ikon prefix ber-*semantic label*, validasi saat pengguna mengetik. |
| `FinoraBottomNav` | NavigationBar M3: Beranda, Transaksi, Anggaran, Profil; indikator Soft Green, tooltip tiap tujuan. |
| `EmptyState` / `LoadingState` / `ErrorState` | Ilustrasi ikon dalam lingkaran lembut + pesan ramah; skeleton berdenyut; error dengan tombol "Coba lagi". |
| `CashflowBarChart` | Batang berpasangan Pemasukan (hijau tua) vs Pengeluaran (hijau lembut), animasi tumbuh, ketuk untuk detail nominal. |
| `DonutChart` | Porsi pengeluaran per kategori dengan warna kategori, animasi menyapu, total di tengah. |
| `PeriodSwitcher` | Kapsul "‹ November 2026 ›" untuk berpindah periode. |

## 6. Ikonografi

Ikon Material *outlined/rounded* yang minimalis. Ikon kategori dipilih dari daftar tetap (`CategoryIcons`) agar *tree shaking* ikon tetap aktif di build rilis: motor (`two_wheeler`) untuk transportasi, toko (`storefront`) untuk hasil usaha, `volunteer_activism` untuk sedekah, `mosque`, `qr_code_2` untuk QRIS, dompet untuk e-wallet.

## 7. Navigasi & Alur

```
Splash ─┬─> Onboarding (pertama kali) ─> Masuk ─┬─> Beranda
        ├─> Masuk (belum login) ─────────────────┤
        └─> Beranda (sesi aktif)                 └─ Daftar
Beranda ⇄ Transaksi ⇄ Anggaran ⇄ Profil   (bottom navigation, state tiap tab dipertahankan)
FAB (+) di Beranda/Transaksi/Anggaran ─> Tambah Transaksi (modal layar penuh)
Beranda ─> Statistik (ikon grafik, aksi cepat, kartu ringkasan, "Statistik" di grafik)
Statistik ─ ketuk kategori ─> tab Transaksi dengan filter kategori tsb.
Profil ─> Pengaturan, Ubah Profil, Kelola Kategori, Tentang, Keluar
```

Tombol kembali Android di tab selain Beranda akan kembali ke Beranda terlebih dahulu.

## 8. Animasi (halus & hemat)

| Interaksi | Implementasi |
|---|---|
| Splash | Logo *scale + fade* (easeOutBack), teks menyusul |
| Onboarding | PageView + indikator titik melebar (AnimatedContainer), gelembung ilustrasi muncul bertahap |
| Transisi halaman | Fade + geser 6% (`FinoraPageRoute`), modal tambah transaksi naik dari bawah |
| Kartu & daftar | `FadeSlideIn` bertahap (maks. 8 item ditunda) |
| Tombol | Skala 0,97 saat ditekan |
| Progress anggaran | Tumbuh dari 0 (600 ms) |
| Grafik | Batang tumbuh & donat menyapu (900 ms) |
| Ganti tema | Animasi tema 350 ms |
| Feedback | Snackbar mengambang + getaran ringan saat transaksi tersimpan; dialog konfirmasi sebelum menghapus; Urungkan setelah hapus |

Animasi otomatis dimatikan bila pengguna mengaktifkan "kurangi animasi" di perangkat (`MediaQuery.disableAnimations`).

## 9. Responsif

- Semua halaman memakai `SafeArea`/AppBar, aman untuk notch, status bar, dan navigation bar (edge-to-edge).
- Form & sheet memakai scroll + `viewInsets` sehingga tidak tertutup keyboard; geser daftar menutup keyboard.
- Nominal panjang dibungkus `FittedBox` agar tidak overflow; teks panjang dipotong dengan elipsis.
- Grid kategori menyesuaikan jumlah kolom (3–6) dengan lebar layar; halaman auth dibatasi lebar 480 dp di tablet.
- Orientasi dikunci potret untuk ponsel.

## 10. Aksesibilitas

- Kontras (dihitung dengan rumus WCAG 2.1): teks utama `#202A26` di atas Cream ≈ 13,9:1; putih di atas Forest Green ≈ 12,2:1; teks muted `#66736D` di atas putih ≈ 5,0:1; merah `#DC2626` di atas putih ≈ 4,8:1. Hijau Success `#16A34A` hanya ≈ 3,3:1 di atas putih, jadi dipakai untuk ikon/lencana; **teks nominal pemasukan** memakai varian `successText` `#15803D` (≈ 5,0:1) agar memenuhi WCAG AA.
- Semua `IconButton` memiliki `tooltip`; ikon informatif memiliki `semanticLabel`; grafik memiliki deskripsi Semantics berisi angka.
- Item transaksi dibaca sebagai satu kalimat ("Makan di warung, Pengeluaran -Rp15.000").
- Form memiliki label jelas & pesan kesalahan berbahasa Indonesia ("Nominal harus lebih dari nol").
- Status anggaran tidak hanya dibedakan warna, tetapi juga ikon & teks ("Hampir habis").

## 11. Identitas Lokal Indonesia

| Aspek | Penerapan |
|---|---|
| Bahasa | Seluruh UI Bahasa Indonesia natural: Beranda, Total Saldo, Transaksi Terbaru, Sisa Anggaran |
| Mata uang | `Rp5.250.000` (titik ribuan, tanpa spasi), ringkas `Rp1,5 jt` / `Rp750 rb` di grafik |
| Tanggal | `Jumat, 13 November 2026`, jam `14.30 WIB`, zona Asia/Jakarta, minggu mulai **Senin** (statistik & kalender) |
| Kategori | Gaji, Uang Saku, Hasil Usaha, Freelance, Beasiswa, Bonus, Hadiah · Makanan & Minuman, Transportasi, Belanja, Pendidikan, Pulsa & Internet, Tagihan Listrik, Kebutuhan Rumah, Kesehatan, Hiburan, Sedekah & Donasi, Lainnya |
| Metode bayar | Tunai, Transfer Bank, QRIS, GoPay, OVO, DANA, ShopeePay, Kartu Debit, Kartu Kredit (hanya pencatatan) |
| Contoh & saran | "Makan di warung", "Bensin motor", "Parkir", "Token listrik kos", "Pembayaran UKT", "Sedekah Jumat", "THR" |
| Tips harian | Disesuaikan status pengguna (mahasiswa/pekerja/pelaku usaha) |
| Ilustrasi | Disusun dari ikon & kartu mini (dompet, warung, motor, QRIS, GoPay) — tanpa gambar stok luar negeri |

## 12. File Figma

Desain lengkap dibangun oleh plugin di `design/figma-plugin/` (lihat README-nya): variabel warna `FINORA Light`/`FINORA Dark`, spacing, 10 text style Inter, 44 ikon, komponen reusable (terang & gelap), serta 12 layar × 2 mode. Teks, warna, dan komponen di Figma memakai token yang sama dengan kode Flutter.

Tangkapan layar aplikasi sungguhan belum tersedia karena aplikasi belum dijalankan di perangkat; ambil setelah `flutter run` (mis. `flutter screenshot`).
