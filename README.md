# Sistem Manajemen Bisnis Online Decant Parfum — RbFragrance

Aplikasi web internal berbasis **PHP Native** dan **PostgreSQL** untuk mengelola operasional bisnis online decant parfum **RbFragrance** (Shopee & Tokopedia). Dibuat untuk memenuhi Tugas Proyek Mata Kuliah Basis Data (Fase 4).

## Anggota Kelompok — Paralel P4 (Kelompok 1)

| Nama | NIM |
| :--- | :--- |
| Anggito Abimanyu | M0403251007 |
| Abiyyu Daffa' Fadhilah Hamzah | M0403251060 |
| William Jonathan Pasongly | M0403251102 |

## Fitur Utama per Peran (RBAC)

- **Pemilik Usaha**
  - Melihat **Dashboard Bisnis** (total pendapatan valid, perbandingan omzet Shopee vs Tokopedia, dan ringkasan tim).
  - CRUD penuh pada data **Staf**, **Toko Online** (Shopee/Tokopedia), dan profil **Pemilik Usaha**.
  - Akses *view-only* pada *Supply & Stok*, *Pesanan*, dan *Pelanggan*.
- **Manajer**
  - Melihat **Dashboard Analisis Decant Terlaris & Prioritas Restock** (Top 6 varian terlaris, peminat per ukuran 2/5/10 ml, dan botol dengan sisa volume kritis).
  - CRUD penuh pada *Supply & Stok*, *Pesanan*, *Pelanggan*, dan *Toko Online*, serta melihat daftar staf (tanpa nominal gaji).
- **Staff Supplier** *(langsung ke halaman Supply & Stok)*
  - CRUD **Sumber Pengadaan** (*Marketplace Resmi* / *Second Hand*), **Produk Utuh** (termasuk verifikasi botol), dan **Varian Decant** (2 ml, 5 ml, 10 ml).
- **Staff Marketing** *(langsung ke halaman Pesanan)*
  - CRUD **Pesanan** multi-item (filter status & Shopee/Tokopedia), memantau **Antrean Racik**, memperbarui status **Pembayaran** (*Lunas*), memperbarui **Kurir & Nomor Resi**, serta CRUD **Pelanggan**.
  - Akses *view-only* pada *Supply & Stok*.

## Struktur Folder

```text
rbfragrance/
├── index.php
├── assets/
│   ├── css/style.css
│   └── js/app.js
├── config/
│   ├── auth.php
│   └── db.php
├── database/
│   ├── schema.sql              # DDL 15 tabel + constraint (PK, FK, UNIQUE, CHECK)
│   ├── triggers_views.sql      # 10 trigger aturan bisnis + 6 view laporan
│   ├── seed.sql                # Data awal & akun demo
│   └── rbfragrance_export.sql  # Dump lengkap siap impor
├── includes/
│   └── layout.php
└── pages/
    ├── dashboard.php
    ├── login.php
    ├── logout.php
    ├── pelanggan.php
    ├── pesanan.php
    ├── pesanan_buat.php
    ├── staf_toko.php
    └── supply.php
```

## Cara Setup Database

1. Pastikan layanan **PostgreSQL** aktif, lalu buka DBeaver / pgAdmin / `psql`.
2. Buat database baru:
   ```sql
   CREATE DATABASE rbfragrance;
   ```
3. Impor file `database/rbfragrance_export.sql`, **atau** jalankan 3 file berikut secara berurutan:
   - `database/schema.sql`
   - `database/triggers_views.sql`
   - `database/seed.sql`

## Konfigurasi & Menjalankan Aplikasi (XAMPP)

1. Salin folder `rbfragrance/` ke dalam `C:\xampp\htdocs\rbfragrance`.
2. Aktifkan ekstensi PostgreSQL pada `C:\xampp\php\php.ini` (pastikan `extension=pgsql` tidak diberi tanda `;`).
3. Isi password PostgreSQL Anda pada `config/db.php`:
   ```php
   $host     = 'localhost';
   $dbname   = 'rbfragrance';
   $user     = 'postgres';
   $password = 'password_postgres_anda';
   ```
4. Jalankan **Apache** melalui XAMPP Control Panel.
5. Buka browser dan akses `http://localhost/rbfragrance/`.

## Akun Demo

Semua akun demo menggunakan password: `password`

| Peran | Email |
| :--- | :--- |
| Pemilik Usaha | `pemilik@rbfragrance.id` |
| Manajer | `manajer@rbfragrance.id` |
| Supplier | `supplier1@rbfragrance.id` |
| Marketing | `marketing1@rbfragrance.id` |
