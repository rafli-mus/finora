# FINORA — Dokumentasi Database

FINORA versi awal menyimpan seluruh data **secara lokal** di perangkat menggunakan **SQLite** (paket `sqflite`). Tidak ada backend, API key, atau kredensial rahasia.

- Nama file: `finora.db` (folder database bawaan aplikasi, dari `getDatabasesPath()`)
- Versi skema: **1** (`DatabaseSchema.version`)
- Foreign key: aktif (`PRAGMA foreign_keys = ON` di `onConfigure`)
- Kode: `lib/database/database_schema.dart`, `lib/database/app_database.dart`, `lib/database/demo_data.dart`

---

## 1. Diagram Relasi

```
┌──────────────┐ 1      n ┌────────────────┐ n      1 ┌──────────────┐
│    users     │──────────│  transactions  │──────────│  categories  │
│──────────────│          │────────────────│          │──────────────│
│ id (PK)      │          │ id (PK)        │          │ id (PK)      │
│ name         │          │ user_id (FK)   │          │ name         │
│ email (UNQ)  │          │ type           │          │ type         │
│ password_hash│          │ amount         │          │ icon_key     │
│ salt         │          │ category_id(FK)│          │ color        │
│ occupation   │          │ payment_method │          │ is_default   │
│ avatar_color │          │ date           │          │ sort_order   │
│ created_at   │          │ note           │          └──────┬───────┘
└──────┬───────┘          │ created_at     │                 │
       │ 1                │ updated_at     │                 │ (logis)
       │                  └────────────────┘                 │
       │ n                                                   │
┌──────┴─────────────────────────────┐                       │
│              budgets               │───────────────────────┘
│────────────────────────────────────│
│ id (PK) · user_id (FK) · year ·    │
│ month · category_id · amount       │
│ UNIQUE(user_id, year, month,       │
│        category_id)                │
└────────────────────────────────────┘

┌──────────────┐
│   settings   │  key-value: tema, sesi, onboarding, notifikasi, dsb.
└──────────────┘
```

## 2. Tabel

### 2.1 `users` — profil pengguna

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT PK | Contoh `usr_…` atau `demo_nadia` |
| `name` | TEXT NOT NULL | Nama lengkap |
| `email` | TEXT NOT NULL UNIQUE | Disimpan huruf kecil, dipakai untuk masuk |
| `password_hash` | TEXT NOT NULL | SHA-256 dari `salt::password` |
| `salt` | TEXT NOT NULL | Salt acak 16 byte (base64url) per pengguna |
| `occupation` | TEXT | `student` / `worker` / `business` / `other` |
| `avatar_color` | INTEGER | Warna avatar (ARGB 32-bit) |
| `created_at` | TEXT | ISO-8601, waktu WIB |

> Kata sandi tidak pernah disimpan dalam bentuk asli. Hash lokal ini cukup untuk akun offline; saat backend tersedia, autentikasi sebaiknya dipindah ke server.

### 2.2 `categories` — kategori transaksi

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT PK | Bawaan: `inc_gaji`, `exp_makanan`, …; buatan pengguna: `cat_…` |
| `name` | TEXT | Nama tampilan, contoh "Makanan & Minuman" |
| `type` | TEXT CHECK | `income` atau `expense` |
| `icon_key` | TEXT | Kunci ikon (dipetakan di `CategoryIcons`) |
| `color` | INTEGER | Warna ARGB |
| `is_default` | INTEGER | 1 = bawaan (bisa diubah, tidak bisa dihapus) |
| `sort_order` | INTEGER | Urutan tampil; "Lainnya" = 99 |

Kategori bawaan (19):

- **Pemasukan**: Gaji, Uang Saku, Hasil Usaha, Freelance, Beasiswa, Bonus, Hadiah, Lainnya (`inc_lainnya`)
- **Pengeluaran**: Makanan & Minuman, Transportasi, Belanja, Pendidikan, Pulsa & Internet, Tagihan Listrik, Kebutuhan Rumah, Kesehatan, Hiburan, Sedekah & Donasi, Lainnya (`exp_lainnya`)

Kategori bersifat global di perangkat (dipakai semua akun lokal).

### 2.3 `transactions` — catatan keuangan

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT PK | `trx_…` (string, siap sinkron dengan UUID server) |
| `user_id` | TEXT FK → users.id | `ON DELETE CASCADE` |
| `type` | TEXT CHECK | `income` / `expense` |
| `amount` | INTEGER CHECK (> 0) | **Rupiah utuh** (bukan `double`) agar bebas galat pembulatan |
| `category_id` | TEXT FK → categories.id | |
| `payment_method` | TEXT | `cash`, `bank_transfer`, `qris`, `gopay`, `ovo`, `dana`, `shopeepay`, `debit_card`, `credit_card` |
| `date` | TEXT | `YYYY-MM-DD`, tanggal lokal WIB |
| `note` | TEXT | Catatan, maks. 80 karakter di UI |
| `created_at` | TEXT | ISO-8601 WIB |
| `updated_at` | TEXT | ISO-8601 WIB |

Index: `idx_transactions_user_date (user_id, date)` untuk daftar & statistik.

### 2.4 `budgets` — anggaran bulanan

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | TEXT PK | `bdg_…` |
| `user_id` | TEXT FK → users.id | `ON DELETE CASCADE` |
| `year`, `month` | INTEGER | Bulan anggaran (1–12) |
| `category_id` | TEXT | `_total` = total anggaran bulanan, selain itu id kategori pengeluaran |
| `amount` | INTEGER CHECK (> 0) | Batas dalam Rupiah |

`UNIQUE(user_id, year, month, category_id)` menjamin satu anggaran per kategori per bulan. `upsert` menghapus entri lama dengan kunci yang sama lalu menyimpan nilai baru dalam satu transaksi SQL.

### 2.5 `settings` — preferensi key-value

| Key | Nilai | Fungsi |
|---|---|---|
| `dark_mode` | `true`/`false` | Preferensi tema (dibaca sebelum UI tampil) |
| `onboarding_done` | `true` | Lewati onboarding setelah pertama kali |
| `session_user_id` | id pengguna | Sesi tetap aktif setelah aplikasi ditutup |
| `notifications_enabled` | `true`/`false` | Peringatan anggaran di dalam aplikasi |
| `budget_alert_threshold` | `70`/`80`/`90` | Ambang status "hampir habis" |
| `hide_balance` | `true`/`false` | Samarkan saldo di Beranda |

## 3. Alur Data

```
UI (features/*)  ──watch/read──►  Providers (Riverpod)  ──►  Repository (kontrak)
       ▲                               │                        │
       │ rebuild otomatis               │ hitung ulang           ▼
       └─────────── dashboard/statistik/anggaran ◄──  Local*Repository (SQLite)
```

1. Pengguna menyimpan transaksi → `TransactionsNotifier.add()` → `LocalTransactionRepository.add()`.
2. Notifier memuat ulang daftar → `transactionsProvider` berubah.
3. `dashboardProvider`, `statisticsProvider`, `budgetOverviewProvider`, dan `filteredTransactionsProvider` **diturunkan** dari `transactionsProvider`, sehingga Beranda, Statistik, dan Anggaran **otomatis diperbarui** tanpa kode tambahan.
4. Saldo **tidak disimpan**; selalu dihitung dari transaksi (`FinanceCalculator.summarize`) agar tidak pernah tidak sinkron.

## 4. Operasi Penting

| Operasi | Implementasi |
|---|---|
| CRUD transaksi | `LocalTransactionRepository` (`add`, `update`, `delete`, `getAll`, `getById`) |
| Hapus + Urungkan | Penghapusan optimistis di state, lalu `restore()` menyisipkan kembali baris yang sama |
| Hapus kategori buatan | Dalam satu transaksi SQL: transaksi dipindah ke "Lainnya", anggarannya dihapus, kategori dihapus |
| Salin anggaran bulan lalu | `BudgetsNotifier.copyFromPreviousMonth()` |
| Hapus semua data akun | `deleteAllForUser` untuk transaksi & anggaran |
| Data demo | `AppDatabase.seedDemoAccount` saat DB pertama dibuat; `seedDemoData` dari menu Pengaturan |

## 5. Data Demo

Dibuat oleh `DemoData` relatif terhadap tanggal hari ini (WIB) untuk 3 bulan terakhir — tidak pernah membuat transaksi di masa depan. Akun: **Nadia Putri**, `nadia@finora.id` / `finora123`. Data ini hanya contoh, dapat diubah/dihapus, dan bukan data keuangan sungguhan.

## 6. Migrasi Skema

`AppDatabase.open()` menyediakan `onUpgrade`. Untuk menambah kolom di versi berikutnya:

1. Naikkan `DatabaseSchema.version` menjadi 2.
2. Di `onUpgrade`, jalankan `if (oldVersion < 2) await db.execute('ALTER TABLE transactions ADD COLUMN …');`
3. Perbarui `toMap`/`fromMap` model terkait dan tambahkan test.

## 7. Integrasi Backend (Rencana)

Kontrak di `lib/repositories/` sengaja tidak bergantung pada SQLite. Langkah integrasi API:

1. Buat `lib/services/api_client.dart` (mis. memakai `http`/`dio`), baca *base URL* dari `--dart-define`, **jangan** menanam API key di kode.
2. Buat `ApiTransactionRepository implements TransactionRepository` (dan seterusnya).
3. Ganti binding di `lib/providers/core_providers.dart`, atau buat repository gabungan (cache lokal + sinkron ke server) memanfaatkan `updated_at`.
4. Pindahkan autentikasi ke server (token disimpan aman, mis. `flutter_secure_storage`).

Tidak ada layar yang perlu diubah karena UI hanya mengenal kontrak repository.

## 8. Lokasi & Privasi

Database berada di sandbox aplikasi dan ikut terhapus saat aplikasi di-*uninstall*. Data tidak dikirim ke mana pun. Untuk mengatur ulang aplikasi sepenuhnya, hapus data aplikasi dari pengaturan sistem perangkat.
