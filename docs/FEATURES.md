# Dokumentasi Fitur FINORA

Dokumen ini menjelaskan perilaku setiap halaman beserta file kodenya.

## Ringkasan Navigasi

| Rute | Halaman | File |
|---|---|---|
| `/` | Splash | `lib/features/splash/splash_screen.dart` |
| `/onboarding` | Onboarding | `lib/features/onboarding/onboarding_screen.dart` |
| `/login` | Masuk | `lib/features/auth/login_screen.dart` |
| `/register` | Daftar | `lib/features/auth/register_screen.dart` |
| `/main` | Kerangka 4 tab (Beranda, Transaksi, Anggaran, Profil) | `lib/features/shell/main_shell.dart` |
| `/transaction/add` | Tambah / Ubah Transaksi | `lib/features/transactions/add_transaction_screen.dart` |
| `/transaction/detail` | Detail Transaksi | `lib/features/transactions/transaction_detail_screen.dart` |
| `/statistics` | Statistik | `lib/features/statistics/statistics_screen.dart` |
| `/settings` | Pengaturan | `lib/features/settings/settings_screen.dart` |
| `/profile/edit` | Ubah Profil | `lib/features/profile/edit_profile_screen.dart` |
| `/settings/categories` | Kelola Kategori | `lib/features/settings/category_manager_screen.dart` |

Rute yang tidak dikenal menampilkan halaman "Halaman tidak ditemukan" dengan tombol kembali (tidak pernah layar kosong).

---

## 1. Splash Screen
- Latar Forest Green, logo FINORA muncul dengan animasi *scale + fade*, lalu tagline.
- Setelah ±1,7 detik: belum pernah onboarding → **Onboarding**; belum masuk → **Masuk**; sesi aktif → **Beranda**.
- Jika database gagal dibuka, `BootErrorApp` menampilkan pesan kesalahan yang jelas.

## 2. Onboarding
- 3 halaman: *Catat Pemasukan & Pengeluaran*, *Atur Anggaran Bulanan*, *Pantau Lewat Statistik*.
- Ilustrasi berupa kartu-kartu mini kehidupan sehari-hari (uang saku, makan di warung, QRIS, bensin motor, GoPay, progress anggaran).
- Tombol **Lewati** dan **Lanjut / Mulai Sekarang**; status selesai disimpan sehingga tidak muncul lagi.

## 3. Masuk & Daftar
- Masuk dengan email + kata sandi (validasi format email, kata sandi wajib).
- **Coba dengan Akun Demo** → masuk ke akun Nadia Putri yang berisi data contoh.
- Daftar: nama, email, **status** (Mahasiswa/Pelajar, Pekerja/Karyawan, Pelaku Usaha, Lainnya), kata sandi minimal 8 karakter + konfirmasi. Email yang sudah dipakai ditolak.
- Kata sandi disimpan sebagai hash SHA-256 + salt. Sesi tersimpan, sehingga pengguna tetap masuk setelah aplikasi ditutup.

## 4. Beranda (Dashboard)
- Sapaan sesuai jam WIB ("Selamat pagi/siang/sore/malam") + nama depan + avatar (ketuk → Profil).
- **Total Saldo** = semua pemasukan − semua pengeluaran; tombol mata untuk menyembunyikan nominal (tersimpan).
- Mini-stat: selisih bulan ini dan rasio tabungan.
- Banner peringatan bila ada anggaran bulan ini yang hampir habis/terlampaui (jika notifikasi aktif) → ketuk ke tab Anggaran.
- Kartu **Pemasukan** & **Pengeluaran** bulan berjalan (ketuk → Statistik).
- Aksi cepat: Pemasukan, Pengeluaran, Statistik, Anggaran.
- Grafik **Arus Kas 6 Bulan** (ketuk batang untuk nominal).
- **Tips hari ini** sesuai status pengguna.
- **Transaksi Terbaru** (5 terakhir) + "Lihat semua"; empty state dengan tombol tambah.
- Tarik ke bawah untuk memuat ulang.

## 5. Transaksi
- Pencarian langsung berdasarkan catatan, nama kategori, metode pembayaran, atau angka nominal.
- Segmen **Semua / Pemasukan / Pengeluaran**.
- Tombol filter (dengan lencana jumlah filter aktif): kategori (multi-pilih) & rentang tanggal (Hari ini, 7 hari terakhir, Bulan ini, Bulan lalu, atau pilih di kalender).
- Chip filter aktif dapat dihapus satu per satu; tombol **Reset** menghapus semua.
- Ringkasan hasil: jumlah transaksi, total masuk & keluar.
- Dikelompokkan per tanggal dengan label "Hari ini", "Kemarin", atau "Selasa, 10 November 2026" + selisih harian.
- Ketuk item → Detail. **Geser ke kiri** → konfirmasi → hapus, dengan tombol **Urungkan** di snackbar.

## 6. Tambah / Ubah Transaksi
- Jenis: Pengeluaran / Pemasukan (mengganti jenis mengosongkan kategori yang tidak cocok).
- Nominal dengan format otomatis (`1500000` → `1.500.000`), nominal cepat Rp10 rb–Rp500 rb.
- Kategori dalam grid ikon; **Kategori baru** langsung dari form.
- Tanggal: chip Hari ini / Kemarin atau kalender Indonesia (minggu dimulai Senin, tidak bisa memilih tanggal masa depan).
- Metode pembayaran: Tunai, Transfer Bank, QRIS, GoPay, OVO, DANA, ShopeePay, Kartu Debit, Kartu Kredit (hanya pencatatan).
- Catatan (maks. 80 karakter) dengan saran sesuai kategori, mis. "Makan di warung", "Token listrik", "Sedekah Jumat".
- Validasi: nominal wajib & > 0, kategori wajib, tanggal valid & tidak melebihi hari ini.
- Setelah disimpan: snackbar sukses + getaran ringan; jika pengeluaran membuat anggaran kategori ≥ ambang atau terlampaui, snackbar berubah menjadi peringatan. Beranda, Statistik, dan Anggaran otomatis diperbarui.

## 7. Detail Transaksi
- Ikon kategori, lencana jenis, nominal besar bertanda, catatan.
- Rincian: kategori, tanggal lengkap, metode pembayaran, catatan, waktu dicatat & diperbarui (WIB).
- **Ubah Transaksi** (form yang sama, terisi) dan **Hapus Transaksi** (konfirmasi + Urungkan).

## 8. Anggaran
- Pilih bulan dengan ‹ › (ketuk label untuk kembali ke bulan ini).
- **Anggaran Bulanan**: atur/ubah/hapus total; tampil **Sisa Anggaran**, terpakai dari total, progress beranimasi, persentase, status, dan "Batas aman RpX/hari untuk N hari tersisa".
- **Anggaran per Kategori**: tambah (pilih kategori pengeluaran + nominal), ubah, hapus; diurutkan dari pemakaian tertinggi.
- Status: **Masih aman** (hijau), **Hampir habis** (kuning, ≥ ambang 70/80/90%), **Anggaran terlampaui** (merah).
- **Salin anggaran bulan lalu** saat bulan terpilih belum punya anggaran.
- Info pengeluaran yang belum punya anggaran.

## 9. Statistik
- Segmen **Mingguan** (Senin–Minggu), **Bulanan**, **Tahunan** + navigasi periode (tidak bisa ke periode masa depan).
- Kartu total pemasukan, total pengeluaran, **saldo bersih** periode, dan persentase ditabung.
- Grafik batang pemasukan vs pengeluaran: per hari (mingguan), per 7 hari (bulanan), per bulan (tahunan).
- Ringkasan: kategori pengeluaran terbesar (+ porsi & nominal), rata-rata pengeluaran harian (hanya hari yang sudah lewat), jumlah transaksi.
- Grafik donat pengeluaran per kategori (5 terbesar + "Kategori lain") dan daftar lengkap; ketuk kategori → tab Transaksi terfilter kategori tersebut.

## 10. Profil
- Avatar inisial berwarna, nama, email, status, jumlah transaksi, tanggal bergabung.
- Ubah profil (nama, status, warna avatar), ubah kata sandi.
- Mode gelap & notifikasi (sakelar), Kelola Kategori, Pengaturan lainnya, Tentang FINORA, **Keluar** (konfirmasi).

## 11. Pengaturan
- Tampilan: Mode gelap, Sembunyikan saldo.
- Notifikasi: Peringatan anggaran (aktif/nonaktif) + ambang "hampir habis" 70/80/90%.
- Data: Kelola kategori, Isi data demo, Hapus semua transaksi & anggaran (konfirmasi).
- Wilayah: Bahasa Indonesia, Rupiah, Asia/Jakarta (WIB), awal minggu Senin.
- Tentang: versi, deskripsi, lisensi pustaka.

## 12. Kelola Kategori
- Tab Pengeluaran / Pemasukan.
- Tambah kategori: nama (maks. 30, tidak boleh dobel), pilih ikon & warna, pratinjau langsung.
- Kategori bawaan dapat diubah nama/ikon/warnanya; kategori buatan dapat dihapus (transaksi dipindah ke "Lainnya").

## Batasan yang Diketahui
- Foto profil dari galeri belum tersedia (avatar inisial + warna).
- Notifikasi berupa peringatan di dalam aplikasi, belum notifikasi push/terjadwal.
- Belum ada sinkronisasi cloud & login server.
