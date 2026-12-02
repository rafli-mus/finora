# FINORA Design Generator (plugin Figma lokal)

Plugin ini membangun desain FINORA langsung di file Figma kamu sebagai **layer yang bisa diedit** — tanpa kuota Figma MCP dan tanpa koneksi internet.

## Hasil yang dibuat

**Halaman 🎨 Design System**
- Variabel warna `FINORA Light` & `FINORA Dark` (21 token: background, surface, teks, border, brand, status, grafik), variabel `FINORA Spacing` (spacing & radius).
  Dua koleksi terpisah dipakai karena paket Figma Starter hanya mengizinkan 1 mode per koleksi.
- 10 text style `FINORA/…` berbasis Inter (Display, Heading, Title, Body, Caption, Label).
- 44 komponen ikon (`Icon/…`).
- Komponen terang & gelap: Button/Primary, Button/Outlined, Input Field, Transaction Item, Balance Card, Income Card, Expense Card, Budget Progress Card (varian Aman / Hampir habis / Terlampaui), Bottom Navigation (varian tab aktif), Chip (varian terpilih), Settings Row, Empty State, FAB, Status Bar. Teks utama tiap komponen adalah **component property** sehingga bisa diubah dari panel kanan.

**Halaman 📱 Layar — Terang** dan **🌙 Layar — Gelap** (12 layar masing-masing, 390 px):
Splash · Onboarding · Masuk · Daftar · Beranda · Transaksi · Tambah Transaksi · Detail Transaksi · Anggaran · Statistik · Profil · Pengaturan.
Konten memakai data demo Indonesia (Nadia Putri, Rp, WIB, QRIS/GoPay/DANA, kategori lokal) yang konsisten dengan data demo di aplikasi Flutter.

## Cara menjalankan

1. Buka **Figma Desktop** (plugin development tidak bisa dari browser).
2. Buka file tujuan, misalnya `FINORA — Personal Finance Tracker`.
3. Menu **Plugins → Development → Import plugin from manifest…**, pilih `manifest.json` di folder ini.
4. Jalankan **Plugins → Development → FINORA Design Generator**.
5. Tunggu sampai muncul pesan "FINORA selesai dibuat…" (biasanya kurang dari satu menit).

Plugin aman dijalankan ulang: variabel `FINORA…`, text style `FINORA/…`, dan isi tiga halaman FINORA dibuat ulang dari awal. Halaman lain di file tidak disentuh.

## Catatan
- Font **Inter** harus tersedia (bawaan Figma).
- Kode plugin sudah diuji terhadap *mock* Plugin API (struktur, properti komponen, varian), tetapi belum dijalankan di Figma sungguhan dari lingkungan pembuatnya. Jika ada error, pesan kesalahannya muncul saat plugin ditutup — kirimkan pesan itu untuk diperbaiki.
- Panjang progress bar di instance Budget Progress Card disesuaikan bila Figma mengizinkan; bila tidak, bar mengikuti panjang bawaan varian statusnya.
