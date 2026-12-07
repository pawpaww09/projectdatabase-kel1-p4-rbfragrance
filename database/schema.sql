DROP VIEW IF EXISTS v_profil_pelanggan CASCADE;
DROP VIEW IF EXISTS v_antrean_racik CASCADE;
DROP VIEW IF EXISTS v_dead_stock CASCADE;
DROP VIEW IF EXISTS v_profit_per_botol CASCADE;
DROP VIEW IF EXISTS v_top_movers_mingguan CASCADE;
DROP VIEW IF EXISTS v_stok_kritis CASCADE;

DROP TABLE IF EXISTS pengiriman CASCADE;
DROP TABLE IF EXISTS pembayaran CASCADE;
DROP TABLE IF EXISTS detail_pesanan CASCADE;
DROP TABLE IF EXISTS pesanan CASCADE;
DROP TABLE IF EXISTS pelanggan CASCADE;
DROP TABLE IF EXISTS varian_decant CASCADE;
DROP TABLE IF EXISTS produk_utuh CASCADE;
DROP TABLE IF EXISTS secondhand CASCADE;
DROP TABLE IF EXISTS marketplace_resmi CASCADE;
DROP TABLE IF EXISTS sumber_pengadaan CASCADE;
DROP TABLE IF EXISTS toko_tokopedia CASCADE;
DROP TABLE IF EXISTS toko_shopee CASCADE;
DROP TABLE IF EXISTS toko_online CASCADE;
DROP TABLE IF EXISTS staff CASCADE;
DROP TABLE IF EXISTS pemilik_usaha CASCADE;

CREATE TABLE pemilik_usaha (
    id_pemilik      SERIAL PRIMARY KEY,
    nama_pemilik    VARCHAR(60)  NOT NULL,
    nomor_hp        VARCHAR(15)  NOT NULL UNIQUE,
    alamat          VARCHAR(200) NOT NULL,
    email           VARCHAR(80)  NOT NULL UNIQUE,
    password_hash   VARCHAR(60)  NOT NULL
);

CREATE TABLE staff (
    id_staff        SERIAL PRIMARY KEY,
    nama_staff      VARCHAR(60)    NOT NULL,
    nomor_hp        VARCHAR(15)    NOT NULL UNIQUE,
    alamat          VARCHAR(200)   NOT NULL,
    email           VARCHAR(80)    NOT NULL UNIQUE,
    password_hash   VARCHAR(60)    NOT NULL,
    jabatan         VARCHAR(10)    NOT NULL
                    CONSTRAINT chk_staff_jabatan
                    CHECK (jabatan IN ('Manajer', 'Supplier', 'Marketing')),
    gaji            NUMERIC(10, 0) NOT NULL
                    CONSTRAINT chk_staff_gaji
                    CHECK (gaji > 0),
    id_manager      INT            NULL
                    REFERENCES staff(id_staff)
                    ON UPDATE CASCADE
                    ON DELETE SET NULL,
    CONSTRAINT chk_staff_bukan_manager_sendiri
        CHECK (id_manager IS NULL OR id_manager <> id_staff),
    CONSTRAINT chk_manajer_tanpa_atasan
        CHECK (jabatan <> 'Manajer' OR id_manager IS NULL)
);

CREATE TABLE toko_online (
    id_toko_online      SERIAL PRIMARY KEY,
    nama_toko           VARCHAR(60)  NOT NULL,
    platform            VARCHAR(10)  NOT NULL
                        CONSTRAINT chk_toko_platform
                        CHECK (platform IN ('Shopee', 'Tokopedia')),
    deskripsi_toko      VARCHAR(200),
    id_pemilik          INT          NOT NULL
                        REFERENCES pemilik_usaha(id_pemilik)
                        ON UPDATE CASCADE
                        ON DELETE RESTRICT,
    id_staff_marketing  INT          NOT NULL
                        REFERENCES staff(id_staff)
                        ON UPDATE CASCADE
                        ON DELETE RESTRICT
);

CREATE TABLE toko_shopee (
    s_id_toko_online    INT          PRIMARY KEY
                        REFERENCES toko_online(id_toko_online)
                        ON UPDATE CASCADE
                        ON DELETE CASCADE,
    url_toko            VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE toko_tokopedia (
    t_id_toko_online    INT          PRIMARY KEY
                        REFERENCES toko_online(id_toko_online)
                        ON UPDATE CASCADE
                        ON DELETE CASCADE,
    url_toko            VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE sumber_pengadaan (
    id_sumber           SERIAL PRIMARY KEY,
    nama_sumber         VARCHAR(80) NOT NULL,
    jenis_pengadaan     VARCHAR(20) NOT NULL
                        CONSTRAINT chk_jenis_pengadaan
                        CHECK (jenis_pengadaan IN ('Marketplace Resmi', 'Second Hand'))
);

CREATE TABLE marketplace_resmi (
    m_id_sumber             INT          PRIMARY KEY
                            REFERENCES sumber_pengadaan(id_sumber)
                            ON UPDATE CASCADE
                            ON DELETE CASCADE,
    keterangan_verifikasi   VARCHAR(200) NOT NULL,
    kondisi_awal            VARCHAR(150) NULL
);

CREATE TABLE secondhand (
    s_id_sumber             INT          PRIMARY KEY
                            REFERENCES sumber_pengadaan(id_sumber)
                            ON UPDATE CASCADE
                            ON DELETE CASCADE,
    keterangan_verifikasi   VARCHAR(200) NOT NULL,
    kondisi_awal            VARCHAR(150) NOT NULL
                            CONSTRAINT chk_secondhand_kondisi_tidak_kosong
                            CHECK (BTRIM(kondisi_awal) <> '')
);

CREATE TABLE produk_utuh (
    id_produk_utuh      SERIAL PRIMARY KEY,
    nama_parfum         VARCHAR(80)    NOT NULL,
    merk                VARCHAR(50)    NOT NULL,
    volume_asli_ml      SMALLINT       NOT NULL
                        CONSTRAINT chk_produk_volume_asli
                        CHECK (volume_asli_ml > 0),
    sisa_volume_ml      SMALLINT       NOT NULL
                        CONSTRAINT chk_produk_sisa_volume
                        CHECK (sisa_volume_ml >= 0 AND sisa_volume_ml <= volume_asli_ml),
    harga_beli          NUMERIC(10, 0) NOT NULL
                        CONSTRAINT chk_produk_harga_beli
                        CHECK (harga_beli > 0),
    tanggal_beli        DATE           NOT NULL DEFAULT CURRENT_DATE,
    status_verifikasi   VARCHAR(20)    NOT NULL DEFAULT 'Belum Terverifikasi'
                        CONSTRAINT chk_produk_status_verifikasi
                        CHECK (status_verifikasi IN ('Belum Terverifikasi', 'Terverifikasi')),
    id_staff            INT            NOT NULL
                        REFERENCES staff(id_staff)
                        ON UPDATE CASCADE
                        ON DELETE RESTRICT,
    id_sumber           INT            NOT NULL
                        REFERENCES sumber_pengadaan(id_sumber)
                        ON UPDATE CASCADE
                        ON DELETE RESTRICT
);

CREATE TABLE varian_decant (
    id_varian       SERIAL PRIMARY KEY,
    id_produk_utuh  INT           NOT NULL
                    REFERENCES produk_utuh(id_produk_utuh)
                    ON UPDATE CASCADE
                    ON DELETE RESTRICT,
    ukuran_ml       SMALLINT      NOT NULL
                    CONSTRAINT chk_varian_ukuran_ml
                    CHECK (ukuran_ml IN (2, 5, 10)),
    harga_jual      NUMERIC(9, 0) NOT NULL
                    CONSTRAINT chk_varian_harga_jual
                    CHECK (harga_jual > 0),
    CONSTRAINT uq_varian_produk_ukuran
        UNIQUE (id_produk_utuh, ukuran_ml)
);

CREATE TABLE pelanggan (
    id_pelanggan    SERIAL PRIMARY KEY,
    nama_pelanggan  VARCHAR(60)  NOT NULL,
    nomor_hp        VARCHAR(15)  NOT NULL UNIQUE,
    alamat          VARCHAR(200) NOT NULL,
    email           VARCHAR(80)  NULL
);

CREATE TABLE pesanan (
    id_pesanan      SERIAL PRIMARY KEY,
    tanggal_pesanan TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status_pesanan  VARCHAR(20) NOT NULL DEFAULT 'Menunggu Konfirmasi'
                    CONSTRAINT chk_pesanan_status
                    CHECK (status_pesanan IN (
                        'Menunggu Konfirmasi',
                        'Diproses',
                        'Dikirim',
                        'Selesai',
                        'Dibatalkan'
                    )),
    id_pelanggan    INT         NOT NULL
                    REFERENCES pelanggan(id_pelanggan)
                    ON UPDATE CASCADE
                    ON DELETE RESTRICT,
    id_toko_online  INT         NOT NULL
                    REFERENCES toko_online(id_toko_online)
                    ON UPDATE CASCADE
                    ON DELETE RESTRICT,
    id_staff        INT         NOT NULL
                    REFERENCES staff(id_staff)
                    ON UPDATE CASCADE
                    ON DELETE RESTRICT
);

CREATE TABLE detail_pesanan (
    id_pesanan      INT            NOT NULL
                    REFERENCES pesanan(id_pesanan)
                    ON UPDATE CASCADE
                    ON DELETE CASCADE,
    id_varian       INT            NOT NULL
                    REFERENCES varian_decant(id_varian)
                    ON UPDATE CASCADE
                    ON DELETE RESTRICT,
    jumlah_pesanan  SMALLINT       NOT NULL
                    CONSTRAINT chk_detail_jumlah_pesanan
                    CHECK (jumlah_pesanan > 0),
    subtotal_harga  NUMERIC(11, 0) NOT NULL
                    CONSTRAINT chk_detail_subtotal_harga
                    CHECK (subtotal_harga > 0),
    PRIMARY KEY (id_pesanan, id_varian)
);

CREATE TABLE pembayaran (
    id_pembayaran       SERIAL PRIMARY KEY,
    tanggal_pembayaran  TIMESTAMP   NULL,
    metode_pembayaran   VARCHAR(15) NOT NULL
                        CONSTRAINT chk_pembayaran_metode
                        CHECK (metode_pembayaran IN ('Transfer Bank', 'E-Wallet', 'COD')),
    status_pembayaran   VARCHAR(10) NOT NULL DEFAULT 'Pending'
                        CONSTRAINT chk_pembayaran_status
                        CHECK (status_pembayaran IN ('Pending', 'Lunas')),
    id_pesanan          INT         NOT NULL UNIQUE
                        REFERENCES pesanan(id_pesanan)
                        ON UPDATE CASCADE
                        ON DELETE CASCADE
);

CREATE TABLE pengiriman (
    id_pengiriman       SERIAL PRIMARY KEY,
    tanggal_pengiriman  TIMESTAMP   NULL,
    kurir               VARCHAR(30) NOT NULL,
    nomor_resi          VARCHAR(35) NULL UNIQUE,
    status_pengiriman   VARCHAR(20) NOT NULL DEFAULT 'Menunggu'
                        CONSTRAINT chk_pengiriman_status
                        CHECK (status_pengiriman IN (
                            'Menunggu',
                            'Dalam Perjalanan',
                            'Terkirim',
                            'Retur'
                        )),
    id_pesanan          INT         NOT NULL UNIQUE
                        REFERENCES pesanan(id_pesanan)
                        ON UPDATE CASCADE
                        ON DELETE CASCADE
);

CREATE INDEX idx_staff_manager            ON staff(id_manager);
CREATE INDEX idx_toko_pemilik             ON toko_online(id_pemilik);
CREATE INDEX idx_toko_marketing           ON toko_online(id_staff_marketing);
CREATE INDEX idx_produk_staff             ON produk_utuh(id_staff);
CREATE INDEX idx_produk_sumber            ON produk_utuh(id_sumber);
CREATE INDEX idx_produk_verifikasi_sisa   ON produk_utuh(status_verifikasi, sisa_volume_ml);
CREATE INDEX idx_varian_produk            ON varian_decant(id_produk_utuh);
CREATE INDEX idx_pesanan_tanggal_status   ON pesanan(tanggal_pesanan, status_pesanan);
CREATE INDEX idx_pesanan_pelanggan        ON pesanan(id_pelanggan);
CREATE INDEX idx_pesanan_toko             ON pesanan(id_toko_online);
CREATE INDEX idx_detail_varian            ON detail_pesanan(id_varian);
CREATE INDEX idx_pembayaran_status_metode ON pembayaran(status_pembayaran, metode_pembayaran);
CREATE INDEX idx_pengiriman_status        ON pengiriman(status_pengiriman);
