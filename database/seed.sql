BEGIN;

INSERT INTO pemilik_usaha (id_pemilik, nama_pemilik, nomor_hp, alamat, email, password_hash) VALUES
(1, 'Anggito Abimanyu', '081110002201', 'Jl. Kemang Raya No. 45, Jakarta Selatan', 'pemilik@rbfragrance.id', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi');

INSERT INTO staff (id_staff, nama_staff, nomor_hp, alamat, email, password_hash, jabatan, gaji, id_manager) VALUES
(1, 'William Jonathan',     '081210003301', 'Jl. Tebet Barat Dalam No. 12, Jakarta Selatan', 'manajer@rbfragrance.id',    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Manajer',   9500000, NULL),
(2, 'Abiyyu Daffa',         '081210003302', 'Jl. Rawamangun Muka No. 8, Jakarta Timur',      'supplier1@rbfragrance.id',  '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Supplier',  5800000, 1),
(3, 'Fajar Nugroho',        '081210003303', 'Jl. Margonda Raya No. 102, Depok',              'supplier2@rbfragrance.id',  '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Supplier',  5500000, 1),
(4, 'Arief Adhi Wicaksono', '081210003304', 'Jl. Bintaro Utama Blok E2, Tangerang Selatan',  'marketing1@rbfragrance.id', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Marketing', 6200000, 1),
(5, 'Bagas Saputra',        '081210003305', 'Jl. Kalibata Selatan No. 27, Jakarta Selatan',  'marketing2@rbfragrance.id', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Marketing', 6000000, 1);

INSERT INTO toko_online (id_toko_online, nama_toko, platform, deskripsi_toko, id_pemilik, id_staff_marketing) VALUES
(1, 'RbFragrance Official Shopee',    'Shopee',    'Toko resmi decant parfum designer & niche di Shopee',    1, 4),
(2, 'RbFragrance Official Tokopedia', 'Tokopedia', 'Toko resmi decant parfum designer & niche di Tokopedia', 1, 5);

INSERT INTO toko_shopee (s_id_toko_online, url_toko) VALUES
(1, 'https://shopee.co.id/rbfragrance.official');

INSERT INTO toko_tokopedia (t_id_toko_online, url_toko) VALUES
(2, 'https://www.tokopedia.com/rbfragrance-official');

INSERT INTO sumber_pengadaan (id_sumber, nama_sumber, jenis_pengadaan) VALUES
(1, 'C&F Perfumery Official Store',             'Marketplace Resmi'),
(2, 'Komunitas Fraghead Indonesia (Pre-loved)', 'Second Hand');

INSERT INTO marketplace_resmi (m_id_sumber, keterangan_verifikasi, kondisi_awal) VALUES
(1, 'Invoice resmi C&F, segel BPOM utuh, batch code terverifikasi', NULL);

INSERT INTO secondhand (s_id_sumber, keterangan_verifikasi, kondisi_awal) VALUES
(2, 'Verifikasi batch code, cek nozzle, berat botol, dan aroma pembanding', 'Pre-loved 98% full, box original lengkap');

INSERT INTO produk_utuh
    (id_produk_utuh, nama_parfum, merk, volume_asli_ml, sisa_volume_ml, harga_beli, tanggal_beli, status_verifikasi, id_staff, id_sumber)
VALUES
(1, 'Dior Sauvage EDP',           'Dior',                    50,  50,  1150000, CURRENT_DATE - 10, 'Terverifikasi',       2, 1),
(2, 'Bleu de Chanel EDP',         'Chanel',                  50,  50,  1450000, CURRENT_DATE - 9,  'Terverifikasi',       2, 1),
(3, 'Creed Aventus',              'Creed',                   100, 100, 3800000, CURRENT_DATE - 8,  'Terverifikasi',       3, 2),
(4, 'MFK Baccarat Rouge 540 EDP', 'Maison Francis Kurkdjian', 70,  70, 3450000, CURRENT_DATE - 7,  'Terverifikasi',       3, 2),
(5, 'YSL Y EDP',                  'Yves Saint Laurent',      100, 100, 1750000, CURRENT_DATE - 6,  'Terverifikasi',       2, 1),
(6, 'Initio Oud for Greatness',   'Initio',                  90,  90,  3950000, CURRENT_DATE - 2,  'Belum Terverifikasi', 3, 2);

INSERT INTO varian_decant (id_varian, id_produk_utuh, ukuran_ml, harga_jual) VALUES
(1,  1, 2,  65000), (2,  1, 5, 145000), (3,  1, 10, 265000),
(4,  2, 2,  75000), (5,  2, 5, 165000), (6,  2, 10, 305000),
(7,  3, 2, 125000), (8,  3, 5, 285000), (9,  3, 10, 540000),
(10, 4, 2, 145000), (11, 4, 5, 335000), (12, 4, 10, 640000),
(13, 5, 2,  58000), (14, 5, 5, 130000), (15, 5, 10, 240000);

INSERT INTO pelanggan (id_pelanggan, nama_pelanggan, nomor_hp, alamat, email) VALUES
(1, 'Andi Wijaya',         '081311110001', 'Jl. Sudirman Kav. 21, Jakarta Pusat',       'andi.wijaya@gmail.com'),
(2, 'Clarissa Tanuwijaya', '081311110002', 'Cluster Menteng Park No. 9, Jakarta Pusat', 'clarissa.tan@gmail.com'),
(3, 'Budi Santoso',        '081311110003', 'Jl. Dago Pakar Barat No. 14, Bandung',      'budi.santoso@yahoo.com'),
(4, 'Dewi Anggraini',      '081311110004', 'Jl. Darmo Permai Selatan No. 30, Surabaya', 'dewi.anggraini@gmail.com'),
(5, 'Reza Pahlevi',        '081311110005', 'Jl. Kaliurang Km 7, Sleman, Yogyakarta',    'reza.pahlevi@gmail.com'),
(6, 'Putri Rahmawati',     '081311110006', 'Jl. Pajajaran Indah No. 5, Bogor',          'putri.rahma@gmail.com');

INSERT INTO pesanan (id_pesanan, tanggal_pesanan, status_pesanan, id_pelanggan, id_toko_online, id_staff) VALUES
(1, NOW() - INTERVAL '6 days 3 hours', 'Menunggu Konfirmasi', 1, 1, 4),
(2, NOW() - INTERVAL '5 days 4 hours', 'Menunggu Konfirmasi', 2, 2, 5),
(3, NOW() - INTERVAL '4 days 2 hours', 'Menunggu Konfirmasi', 3, 1, 4),
(4, NOW() - INTERVAL '3 days 5 hours', 'Menunggu Konfirmasi', 4, 2, 5),
(5, NOW() - INTERVAL '2 days 4 hours', 'Menunggu Konfirmasi', 5, 1, 4),
(6, NOW() - INTERVAL '1 day 3 hours',  'Menunggu Konfirmasi', 6, 2, 5),
(7, NOW() - INTERVAL '5 hours',        'Menunggu Konfirmasi', 1, 1, 4),
(8, NOW() - INTERVAL '4 days 6 hours', 'Menunggu Konfirmasi', 3, 2, 5);

INSERT INTO detail_pesanan (id_pesanan, id_varian, jumlah_pesanan, subtotal_harga) VALUES
(1, 3,  2, 530000),  (1, 5,  2, 330000),
(2, 9,  2, 1080000), (2, 11, 2, 670000),
(3, 6,  2, 610000),  (3, 2,  2, 290000),
(4, 14, 3, 390000),  (4, 12, 1, 640000),
(5, 2,  1, 145000),  (5, 8,  2, 570000),
(6, 10, 3, 435000),  (6, 15, 1, 240000),
(7, 1,  2, 130000),  (7, 7,  2, 250000),
(8, 12, 1, 640000);

UPDATE pesanan SET status_pesanan = 'Dibatalkan' WHERE id_pesanan = 8;

INSERT INTO pembayaran (id_pembayaran, tanggal_pembayaran, metode_pembayaran, status_pembayaran, id_pesanan) VALUES
(1, NOW() - INTERVAL '6 days 2 hours', 'Transfer Bank', 'Lunas',   1),
(2, NOW() - INTERVAL '5 days 3 hours', 'E-Wallet',      'Lunas',   2),
(3, NOW() - INTERVAL '4 days 1 hour',  'Transfer Bank', 'Lunas',   3),
(4, NOW() - INTERVAL '3 days 4 hours', 'E-Wallet',      'Lunas',   4),
(5, NOW() - INTERVAL '2 days 3 hours', 'Transfer Bank', 'Lunas',   5),
(6, NOW() - INTERVAL '1 day 2 hours',  'E-Wallet',      'Lunas',   6),
(7, NULL,                              'COD',           'Pending', 7),
(8, NULL,                              'COD',           'Pending', 8);

INSERT INTO pengiriman (id_pengiriman, tanggal_pengiriman, kurir, nomor_resi, status_pengiriman, id_pesanan) VALUES
(1, NOW() - INTERVAL '5 days 20 hours', 'JNE YES',      'JNE2026000101', 'Terkirim',         1),
(2, NOW() - INTERVAL '4 days 22 hours', 'SiCepat BEST', 'SCP2026000102', 'Terkirim',         2),
(3, NOW() - INTERVAL '3 days 20 hours', 'J&T Express',  'JNT2026000103', 'Terkirim',         3),
(4, NOW() - INTERVAL '2 days 22 hours', 'AnterAja',     'ANT2026000104', 'Terkirim',         4),
(5, NOW() - INTERVAL '1 day 20 hours',  'JNE Reguler',  'JNE2026000105', 'Dalam Perjalanan', 5),
(6, NULL,                               'SiCepat Reg',  NULL,            'Menunggu',         6),
(7, NULL,                               'J&T Express',  NULL,            'Menunggu',         7),
(8, NULL,                               'J&T COD',      NULL,            'Retur',            8);

UPDATE pesanan SET status_pesanan = 'Diproses' WHERE id_pesanan IN (1, 2, 3, 4, 5, 6);
UPDATE pesanan SET status_pesanan = 'Dikirim'  WHERE id_pesanan IN (1, 2, 3, 4, 5);
UPDATE pesanan SET status_pesanan = 'Selesai'  WHERE id_pesanan IN (1, 2, 3, 4);

SELECT setval(pg_get_serial_sequence('pemilik_usaha',    'id_pemilik'),     (SELECT COALESCE(MAX(id_pemilik), 1)     FROM pemilik_usaha));
SELECT setval(pg_get_serial_sequence('staff',            'id_staff'),       (SELECT COALESCE(MAX(id_staff), 1)       FROM staff));
SELECT setval(pg_get_serial_sequence('toko_online',      'id_toko_online'), (SELECT COALESCE(MAX(id_toko_online), 1) FROM toko_online));
SELECT setval(pg_get_serial_sequence('sumber_pengadaan', 'id_sumber'),      (SELECT COALESCE(MAX(id_sumber), 1)      FROM sumber_pengadaan));
SELECT setval(pg_get_serial_sequence('produk_utuh',      'id_produk_utuh'), (SELECT COALESCE(MAX(id_produk_utuh), 1) FROM produk_utuh));
SELECT setval(pg_get_serial_sequence('varian_decant',    'id_varian'),      (SELECT COALESCE(MAX(id_varian), 1)      FROM varian_decant));
SELECT setval(pg_get_serial_sequence('pelanggan',        'id_pelanggan'),   (SELECT COALESCE(MAX(id_pelanggan), 1)   FROM pelanggan));
SELECT setval(pg_get_serial_sequence('pesanan',          'id_pesanan'),     (SELECT COALESCE(MAX(id_pesanan), 1)     FROM pesanan));
SELECT setval(pg_get_serial_sequence('pembayaran',       'id_pembayaran'),  (SELECT COALESCE(MAX(id_pembayaran), 1)  FROM pembayaran));
SELECT setval(pg_get_serial_sequence('pengiriman',       'id_pengiriman'),  (SELECT COALESCE(MAX(id_pengiriman), 1)  FROM pengiriman));

COMMIT;
