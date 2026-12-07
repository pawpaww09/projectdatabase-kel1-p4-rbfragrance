--
-- PostgreSQL database dump
--

\restrict YlWoKsxh8LHDMpeOB9acoYbYzzQWde2hkQfcbTEgXLrBfMwXtSfiak97it8kP7I

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.varian_decant DROP CONSTRAINT IF EXISTS varian_decant_id_produk_utuh_fkey;
ALTER TABLE IF EXISTS ONLY public.toko_tokopedia DROP CONSTRAINT IF EXISTS toko_tokopedia_t_id_toko_online_fkey;
ALTER TABLE IF EXISTS ONLY public.toko_shopee DROP CONSTRAINT IF EXISTS toko_shopee_s_id_toko_online_fkey;
ALTER TABLE IF EXISTS ONLY public.toko_online DROP CONSTRAINT IF EXISTS toko_online_id_staff_marketing_fkey;
ALTER TABLE IF EXISTS ONLY public.toko_online DROP CONSTRAINT IF EXISTS toko_online_id_pemilik_fkey;
ALTER TABLE IF EXISTS ONLY public.staff DROP CONSTRAINT IF EXISTS staff_id_manager_fkey;
ALTER TABLE IF EXISTS ONLY public.secondhand DROP CONSTRAINT IF EXISTS secondhand_s_id_sumber_fkey;
ALTER TABLE IF EXISTS ONLY public.produk_utuh DROP CONSTRAINT IF EXISTS produk_utuh_id_sumber_fkey;
ALTER TABLE IF EXISTS ONLY public.produk_utuh DROP CONSTRAINT IF EXISTS produk_utuh_id_staff_fkey;
ALTER TABLE IF EXISTS ONLY public.pesanan DROP CONSTRAINT IF EXISTS pesanan_id_toko_online_fkey;
ALTER TABLE IF EXISTS ONLY public.pesanan DROP CONSTRAINT IF EXISTS pesanan_id_staff_fkey;
ALTER TABLE IF EXISTS ONLY public.pesanan DROP CONSTRAINT IF EXISTS pesanan_id_pelanggan_fkey;
ALTER TABLE IF EXISTS ONLY public.pengiriman DROP CONSTRAINT IF EXISTS pengiriman_id_pesanan_fkey;
ALTER TABLE IF EXISTS ONLY public.pembayaran DROP CONSTRAINT IF EXISTS pembayaran_id_pesanan_fkey;
ALTER TABLE IF EXISTS ONLY public.marketplace_resmi DROP CONSTRAINT IF EXISTS marketplace_resmi_m_id_sumber_fkey;
ALTER TABLE IF EXISTS ONLY public.detail_pesanan DROP CONSTRAINT IF EXISTS detail_pesanan_id_varian_fkey;
ALTER TABLE IF EXISTS ONLY public.detail_pesanan DROP CONSTRAINT IF EXISTS detail_pesanan_id_pesanan_fkey;
DROP TRIGGER IF EXISTS trg_volume_ledger_detail_pesanan ON public.detail_pesanan;
DROP TRIGGER IF EXISTS trg_validasi_toko_tokopedia ON public.toko_tokopedia;
DROP TRIGGER IF EXISTS trg_validasi_toko_shopee ON public.toko_shopee;
DROP TRIGGER IF EXISTS trg_validasi_status_pesanan ON public.pesanan;
DROP TRIGGER IF EXISTS trg_validasi_secondhand ON public.secondhand;
DROP TRIGGER IF EXISTS trg_validasi_marketplace_resmi ON public.marketplace_resmi;
DROP TRIGGER IF EXISTS trg_validasi_hierarki_staff ON public.staff;
DROP TRIGGER IF EXISTS trg_kembalikan_stok_pesanan_batal ON public.pesanan;
DROP TRIGGER IF EXISTS trg_cek_verifikasi_varian ON public.varian_decant;
DROP TRIGGER IF EXISTS trg_cek_downgrade_verifikasi ON public.produk_utuh;
DROP INDEX IF EXISTS public.idx_varian_produk;
DROP INDEX IF EXISTS public.idx_toko_pemilik;
DROP INDEX IF EXISTS public.idx_toko_marketing;
DROP INDEX IF EXISTS public.idx_staff_manager;
DROP INDEX IF EXISTS public.idx_produk_verifikasi_sisa;
DROP INDEX IF EXISTS public.idx_produk_sumber;
DROP INDEX IF EXISTS public.idx_produk_staff;
DROP INDEX IF EXISTS public.idx_pesanan_toko;
DROP INDEX IF EXISTS public.idx_pesanan_tanggal_status;
DROP INDEX IF EXISTS public.idx_pesanan_pelanggan;
DROP INDEX IF EXISTS public.idx_pengiriman_status;
DROP INDEX IF EXISTS public.idx_pembayaran_status_metode;
DROP INDEX IF EXISTS public.idx_detail_varian;
ALTER TABLE IF EXISTS ONLY public.varian_decant DROP CONSTRAINT IF EXISTS varian_decant_pkey;
ALTER TABLE IF EXISTS ONLY public.varian_decant DROP CONSTRAINT IF EXISTS uq_varian_produk_ukuran;
ALTER TABLE IF EXISTS ONLY public.toko_tokopedia DROP CONSTRAINT IF EXISTS toko_tokopedia_url_toko_key;
ALTER TABLE IF EXISTS ONLY public.toko_tokopedia DROP CONSTRAINT IF EXISTS toko_tokopedia_pkey;
ALTER TABLE IF EXISTS ONLY public.toko_shopee DROP CONSTRAINT IF EXISTS toko_shopee_url_toko_key;
ALTER TABLE IF EXISTS ONLY public.toko_shopee DROP CONSTRAINT IF EXISTS toko_shopee_pkey;
ALTER TABLE IF EXISTS ONLY public.toko_online DROP CONSTRAINT IF EXISTS toko_online_pkey;
ALTER TABLE IF EXISTS ONLY public.sumber_pengadaan DROP CONSTRAINT IF EXISTS sumber_pengadaan_pkey;
ALTER TABLE IF EXISTS ONLY public.staff DROP CONSTRAINT IF EXISTS staff_pkey;
ALTER TABLE IF EXISTS ONLY public.staff DROP CONSTRAINT IF EXISTS staff_nomor_hp_key;
ALTER TABLE IF EXISTS ONLY public.staff DROP CONSTRAINT IF EXISTS staff_email_key;
ALTER TABLE IF EXISTS ONLY public.secondhand DROP CONSTRAINT IF EXISTS secondhand_pkey;
ALTER TABLE IF EXISTS ONLY public.produk_utuh DROP CONSTRAINT IF EXISTS produk_utuh_pkey;
ALTER TABLE IF EXISTS ONLY public.pesanan DROP CONSTRAINT IF EXISTS pesanan_pkey;
ALTER TABLE IF EXISTS ONLY public.pengiriman DROP CONSTRAINT IF EXISTS pengiriman_pkey;
ALTER TABLE IF EXISTS ONLY public.pengiriman DROP CONSTRAINT IF EXISTS pengiriman_nomor_resi_key;
ALTER TABLE IF EXISTS ONLY public.pengiriman DROP CONSTRAINT IF EXISTS pengiriman_id_pesanan_key;
ALTER TABLE IF EXISTS ONLY public.pemilik_usaha DROP CONSTRAINT IF EXISTS pemilik_usaha_pkey;
ALTER TABLE IF EXISTS ONLY public.pemilik_usaha DROP CONSTRAINT IF EXISTS pemilik_usaha_nomor_hp_key;
ALTER TABLE IF EXISTS ONLY public.pemilik_usaha DROP CONSTRAINT IF EXISTS pemilik_usaha_email_key;
ALTER TABLE IF EXISTS ONLY public.pembayaran DROP CONSTRAINT IF EXISTS pembayaran_pkey;
ALTER TABLE IF EXISTS ONLY public.pembayaran DROP CONSTRAINT IF EXISTS pembayaran_id_pesanan_key;
ALTER TABLE IF EXISTS ONLY public.pelanggan DROP CONSTRAINT IF EXISTS pelanggan_pkey;
ALTER TABLE IF EXISTS ONLY public.pelanggan DROP CONSTRAINT IF EXISTS pelanggan_nomor_hp_key;
ALTER TABLE IF EXISTS ONLY public.marketplace_resmi DROP CONSTRAINT IF EXISTS marketplace_resmi_pkey;
ALTER TABLE IF EXISTS ONLY public.detail_pesanan DROP CONSTRAINT IF EXISTS detail_pesanan_pkey;
ALTER TABLE IF EXISTS public.varian_decant ALTER COLUMN id_varian DROP DEFAULT;
ALTER TABLE IF EXISTS public.toko_online ALTER COLUMN id_toko_online DROP DEFAULT;
ALTER TABLE IF EXISTS public.sumber_pengadaan ALTER COLUMN id_sumber DROP DEFAULT;
ALTER TABLE IF EXISTS public.staff ALTER COLUMN id_staff DROP DEFAULT;
ALTER TABLE IF EXISTS public.produk_utuh ALTER COLUMN id_produk_utuh DROP DEFAULT;
ALTER TABLE IF EXISTS public.pesanan ALTER COLUMN id_pesanan DROP DEFAULT;
ALTER TABLE IF EXISTS public.pengiriman ALTER COLUMN id_pengiriman DROP DEFAULT;
ALTER TABLE IF EXISTS public.pemilik_usaha ALTER COLUMN id_pemilik DROP DEFAULT;
ALTER TABLE IF EXISTS public.pembayaran ALTER COLUMN id_pembayaran DROP DEFAULT;
ALTER TABLE IF EXISTS public.pelanggan ALTER COLUMN id_pelanggan DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.varian_decant_id_varian_seq;
DROP VIEW IF EXISTS public.v_top_movers_mingguan;
DROP VIEW IF EXISTS public.v_stok_kritis;
DROP VIEW IF EXISTS public.v_profit_per_botol;
DROP VIEW IF EXISTS public.v_profil_pelanggan;
DROP VIEW IF EXISTS public.v_dead_stock;
DROP VIEW IF EXISTS public.v_antrean_racik;
DROP TABLE IF EXISTS public.varian_decant;
DROP TABLE IF EXISTS public.toko_tokopedia;
DROP TABLE IF EXISTS public.toko_shopee;
DROP SEQUENCE IF EXISTS public.toko_online_id_toko_online_seq;
DROP TABLE IF EXISTS public.toko_online;
DROP SEQUENCE IF EXISTS public.sumber_pengadaan_id_sumber_seq;
DROP TABLE IF EXISTS public.sumber_pengadaan;
DROP SEQUENCE IF EXISTS public.staff_id_staff_seq;
DROP TABLE IF EXISTS public.staff;
DROP TABLE IF EXISTS public.secondhand;
DROP SEQUENCE IF EXISTS public.produk_utuh_id_produk_utuh_seq;
DROP TABLE IF EXISTS public.produk_utuh;
DROP SEQUENCE IF EXISTS public.pesanan_id_pesanan_seq;
DROP TABLE IF EXISTS public.pesanan;
DROP SEQUENCE IF EXISTS public.pengiriman_id_pengiriman_seq;
DROP TABLE IF EXISTS public.pengiriman;
DROP SEQUENCE IF EXISTS public.pemilik_usaha_id_pemilik_seq;
DROP TABLE IF EXISTS public.pemilik_usaha;
DROP SEQUENCE IF EXISTS public.pembayaran_id_pembayaran_seq;
DROP TABLE IF EXISTS public.pembayaran;
DROP SEQUENCE IF EXISTS public.pelanggan_id_pelanggan_seq;
DROP TABLE IF EXISTS public.pelanggan;
DROP TABLE IF EXISTS public.marketplace_resmi;
DROP TABLE IF EXISTS public.detail_pesanan;
DROP FUNCTION IF EXISTS public.fn_volume_ledger_detail_pesanan();
DROP FUNCTION IF EXISTS public.fn_validasi_toko_tokopedia();
DROP FUNCTION IF EXISTS public.fn_validasi_toko_shopee();
DROP FUNCTION IF EXISTS public.fn_validasi_status_pesanan();
DROP FUNCTION IF EXISTS public.fn_validasi_secondhand();
DROP FUNCTION IF EXISTS public.fn_validasi_marketplace_resmi();
DROP FUNCTION IF EXISTS public.fn_validasi_hierarki_staff();
DROP FUNCTION IF EXISTS public.fn_kembalikan_stok_pesanan_batal();
DROP FUNCTION IF EXISTS public.fn_cek_verifikasi_varian();
DROP FUNCTION IF EXISTS public.fn_cek_downgrade_verifikasi();
-- *not* dropping schema, since initdb creates it
--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS '';


--
-- Name: fn_cek_downgrade_verifikasi(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_cek_downgrade_verifikasi() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_jumlah_varian INT;
BEGIN
    IF OLD.status_verifikasi = 'Terverifikasi'
       AND NEW.status_verifikasi = 'Belum Terverifikasi' THEN
        SELECT COUNT(*)
          INTO v_jumlah_varian
          FROM varian_decant
         WHERE id_produk_utuh = OLD.id_produk_utuh;

        IF v_jumlah_varian > 0 THEN
            RAISE EXCEPTION
                'Gerbang Verifikasi: Status verifikasi produk "%" (ID %) tidak dapat diubah kembali menjadi "Belum Terverifikasi" karena sudah memiliki % varian decant.',
                OLD.nama_parfum, OLD.id_produk_utuh, v_jumlah_varian;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: fn_cek_verifikasi_varian(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_cek_verifikasi_varian() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_nama_parfum       VARCHAR(80);
    v_status_verifikasi VARCHAR(20);
BEGIN
    SELECT nama_parfum, status_verifikasi
      INTO v_nama_parfum, v_status_verifikasi
      FROM produk_utuh
     WHERE id_produk_utuh = NEW.id_produk_utuh;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Produk utuh dengan ID % tidak ditemukan.', NEW.id_produk_utuh;
    END IF;

    IF v_status_verifikasi <> 'Terverifikasi' THEN
        RAISE EXCEPTION
            'Gerbang Verifikasi: Varian decant tidak dapat dibuat untuk produk "%" (ID %) karena status verifikasi masih "%". Verifikasi produk terlebih dahulu.',
            v_nama_parfum, NEW.id_produk_utuh, v_status_verifikasi;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: fn_kembalikan_stok_pesanan_batal(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_kembalikan_stok_pesanan_batal() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    rec RECORD;
BEGIN
    IF OLD.status_pesanan <> 'Dibatalkan'
       AND NEW.status_pesanan = 'Dibatalkan' THEN
        FOR rec IN
            SELECT vd.id_produk_utuh,
                   SUM(vd.ukuran_ml * dp.jumlah_pesanan)::INT AS total_kembali_ml
              FROM detail_pesanan dp
              JOIN varian_decant vd ON vd.id_varian = dp.id_varian
             WHERE dp.id_pesanan = NEW.id_pesanan
             GROUP BY vd.id_produk_utuh
        LOOP
            UPDATE produk_utuh
               SET sisa_volume_ml = LEAST(volume_asli_ml, sisa_volume_ml + rec.total_kembali_ml)
             WHERE id_produk_utuh = rec.id_produk_utuh;
        END LOOP;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: fn_validasi_hierarki_staff(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validasi_hierarki_staff() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_jabatan_manager VARCHAR(10);
    v_jumlah_bawahan  INT;
BEGIN
    IF NEW.jabatan = 'Manajer' AND NEW.id_manager IS NOT NULL THEN
        RAISE EXCEPTION
            'Hierarki Staf: Staf dengan jabatan "Manajer" tidak boleh memiliki id_manager (harus NULL).';
    END IF;

    IF NEW.id_manager IS NOT NULL THEN
        IF NEW.id_staff IS NOT NULL AND NEW.id_manager = NEW.id_staff THEN
            RAISE EXCEPTION
                'Hierarki Staf: Staf tidak boleh menjadi manajer bagi dirinya sendiri.';
        END IF;

        SELECT jabatan
          INTO v_jabatan_manager
          FROM staff
         WHERE id_staff = NEW.id_manager;

        IF NOT FOUND THEN
            RAISE EXCEPTION
                'Hierarki Staf: id_manager (%) tidak ditemukan di tabel staff.',
                NEW.id_manager;
        END IF;

        IF v_jabatan_manager <> 'Manajer' THEN
            RAISE EXCEPTION
                'Hierarki Staf: id_manager (%) harus merujuk ke staf dengan jabatan "Manajer", bukan "%".',
                NEW.id_manager, v_jabatan_manager;
        END IF;
    END IF;

    IF TG_OP = 'UPDATE'
       AND OLD.jabatan = 'Manajer'
       AND NEW.jabatan <> 'Manajer' THEN
        SELECT COUNT(*)
          INTO v_jumlah_bawahan
          FROM staff
         WHERE id_manager = OLD.id_staff;

        IF v_jumlah_bawahan > 0 THEN
            RAISE EXCEPTION
                'Hierarki Staf: Jabatan Manajer (ID %) tidak dapat diubah menjadi "%" karena masih mengawasi % staf bawahan.',
                OLD.id_staff, NEW.jabatan, v_jumlah_bawahan;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: fn_validasi_marketplace_resmi(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validasi_marketplace_resmi() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_jenis VARCHAR(20);
BEGIN
    SELECT jenis_pengadaan INTO v_jenis
      FROM sumber_pengadaan
     WHERE id_sumber = NEW.m_id_sumber;

    IF v_jenis <> 'Marketplace Resmi' THEN
        RAISE EXCEPTION
            'Integritas Subclass: Sumber pengadaan (ID %) berjenis "%", tidak boleh dimasukkan ke tabel marketplace_resmi.',
            NEW.m_id_sumber, v_jenis;
    END IF;
    RETURN NEW;
END;
$$;


--
-- Name: fn_validasi_secondhand(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validasi_secondhand() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_jenis VARCHAR(20);
BEGIN
    SELECT jenis_pengadaan INTO v_jenis
      FROM sumber_pengadaan
     WHERE id_sumber = NEW.s_id_sumber;

    IF v_jenis <> 'Second Hand' THEN
        RAISE EXCEPTION
            'Integritas Subclass: Sumber pengadaan (ID %) berjenis "%", tidak boleh dimasukkan ke tabel secondhand.',
            NEW.s_id_sumber, v_jenis;
    END IF;
    RETURN NEW;
END;
$$;


--
-- Name: fn_validasi_status_pesanan(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validasi_status_pesanan() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_status_pembayaran VARCHAR(10);
BEGIN
    IF TG_OP = 'INSERT' THEN
        IF NEW.status_pesanan <> 'Menunggu Konfirmasi' THEN
            RAISE EXCEPTION
                'Status awal pesanan tidak valid: pesanan baru wajib dimulai dari "Menunggu Konfirmasi" (diterima: "%").',
                NEW.status_pesanan;
        END IF;
        RETURN NEW;
    END IF;

    IF NEW.status_pesanan = OLD.status_pesanan THEN
        RETURN NEW;
    END IF;

    IF OLD.status_pesanan = 'Menunggu Konfirmasi' THEN
        IF NEW.status_pesanan NOT IN ('Diproses', 'Dibatalkan') THEN
            RAISE EXCEPTION
                'Transisi status melompat/tidak valid: dari "Menunggu Konfirmasi" hanya boleh ke "Diproses" atau "Dibatalkan" (diminta: "%").',
                NEW.status_pesanan;
        END IF;

    ELSIF OLD.status_pesanan = 'Diproses' THEN
        IF NEW.status_pesanan NOT IN ('Dikirim', 'Dibatalkan') THEN
            RAISE EXCEPTION
                'Transisi status tidak valid: dari "Diproses" hanya boleh ke "Dikirim" atau "Dibatalkan" (diminta: "%").',
                NEW.status_pesanan;
        END IF;

    ELSIF OLD.status_pesanan = 'Dikirim' THEN
        IF NEW.status_pesanan <> 'Selesai' THEN
            RAISE EXCEPTION
                'Transisi status tidak valid: pesanan berstatus "Dikirim" hanya boleh maju ke "Selesai" dan tidak dapat dibatalkan (diminta: "%").',
                NEW.status_pesanan;
        END IF;

    ELSIF OLD.status_pesanan IN ('Selesai', 'Dibatalkan') THEN
        RAISE EXCEPTION
            'Transisi status ditolak: pesanan (ID %) sudah berstatus final "%" dan tidak dapat diubah ke "%".',
            OLD.id_pesanan, OLD.status_pesanan, NEW.status_pesanan;
    END IF;

    IF NEW.status_pesanan = 'Dikirim' THEN
        SELECT status_pembayaran
          INTO v_status_pembayaran
          FROM pembayaran
         WHERE id_pesanan = NEW.id_pesanan;

        IF NOT FOUND OR v_status_pembayaran <> 'Lunas' THEN
            RAISE EXCEPTION
                'Kunci Pembayaran: Pesanan (ID %) dilarang diubah menjadi "Dikirim" karena pembayaran belum "Lunas" (status pembayaran saat ini: %).',
                NEW.id_pesanan, COALESCE(v_status_pembayaran, 'Belum Ada Data Pembayaran');
        END IF;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: fn_validasi_toko_shopee(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validasi_toko_shopee() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_platform VARCHAR(10);
BEGIN
    SELECT platform INTO v_platform
      FROM toko_online
     WHERE id_toko_online = NEW.s_id_toko_online;

    IF v_platform <> 'Shopee' THEN
        RAISE EXCEPTION
            'Integritas Subclass: Toko (ID %) memiliki platform "%", sehingga tidak boleh dimasukkan ke tabel toko_shopee.',
            NEW.s_id_toko_online, v_platform;
    END IF;
    RETURN NEW;
END;
$$;


--
-- Name: fn_validasi_toko_tokopedia(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_validasi_toko_tokopedia() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_platform VARCHAR(10);
BEGIN
    SELECT platform INTO v_platform
      FROM toko_online
     WHERE id_toko_online = NEW.t_id_toko_online;

    IF v_platform <> 'Tokopedia' THEN
        RAISE EXCEPTION
            'Integritas Subclass: Toko (ID %) memiliki platform "%", sehingga tidak boleh dimasukkan ke tabel toko_tokopedia.',
            NEW.t_id_toko_online, v_platform;
    END IF;
    RETURN NEW;
END;
$$;


--
-- Name: fn_volume_ledger_detail_pesanan(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_volume_ledger_detail_pesanan() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_status_pesanan    VARCHAR(20);
    v_id_produk         INT;
    v_ukuran_ml         SMALLINT;
    v_nama_parfum       VARCHAR(80);
    v_status_verifikasi VARCHAR(20);
    v_sisa_volume       SMALLINT;
    v_volume_asli       SMALLINT;
    v_total_ml          INT;

    v_old_id_produk     INT;
    v_old_ukuran_ml     SMALLINT;
    v_old_total_ml      INT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        SELECT status_pesanan
          INTO v_status_pesanan
          FROM pesanan
         WHERE id_pesanan = NEW.id_pesanan
           FOR UPDATE;

        IF v_status_pesanan IN ('Dikirim', 'Selesai', 'Dibatalkan') THEN
            RAISE EXCEPTION
                'Detail pesanan tidak dapat ditambahkan karena pesanan (ID %) sudah berstatus "%".',
                NEW.id_pesanan, v_status_pesanan;
        END IF;

        SELECT vd.id_produk_utuh, vd.ukuran_ml,
               pu.nama_parfum, pu.status_verifikasi, pu.sisa_volume_ml
          INTO v_id_produk, v_ukuran_ml,
               v_nama_parfum, v_status_verifikasi, v_sisa_volume
          FROM varian_decant vd
          JOIN produk_utuh pu ON pu.id_produk_utuh = vd.id_produk_utuh
         WHERE vd.id_varian = NEW.id_varian
           FOR UPDATE OF pu;

        IF v_status_verifikasi <> 'Terverifikasi' THEN
            RAISE EXCEPTION
                'Gerbang Verifikasi: Varian decant (ID %) dari produk "%" tidak boleh dipesan karena produk belum terverifikasi.',
                NEW.id_varian, v_nama_parfum;
        END IF;

        v_total_ml := v_ukuran_ml * NEW.jumlah_pesanan;

        IF v_total_ml > v_sisa_volume THEN
            RAISE EXCEPTION
                'Stok volume tidak mencukupi untuk produk "%" (ID %): dibutuhkan % ml (% x % ml), sisa tersedia hanya % ml.',
                v_nama_parfum, v_id_produk, v_total_ml, NEW.jumlah_pesanan, v_ukuran_ml, v_sisa_volume;
        END IF;

        UPDATE produk_utuh
           SET sisa_volume_ml = sisa_volume_ml - v_total_ml
         WHERE id_produk_utuh = v_id_produk;

        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        SELECT status_pesanan
          INTO v_status_pesanan
          FROM pesanan
         WHERE id_pesanan = NEW.id_pesanan
           FOR UPDATE;

        IF v_status_pesanan IN ('Dikirim', 'Selesai', 'Dibatalkan') THEN
            RAISE EXCEPTION
                'Detail pesanan tidak dapat diubah karena pesanan (ID %) sudah berstatus "%".',
                NEW.id_pesanan, v_status_pesanan;
        END IF;

        SELECT vd.id_produk_utuh, vd.ukuran_ml
          INTO v_old_id_produk, v_old_ukuran_ml
          FROM varian_decant vd
         WHERE vd.id_varian = OLD.id_varian;

        v_old_total_ml := v_old_ukuran_ml * OLD.jumlah_pesanan;

        UPDATE produk_utuh
           SET sisa_volume_ml = sisa_volume_ml + v_old_total_ml
         WHERE id_produk_utuh = v_old_id_produk;

        SELECT vd.id_produk_utuh, vd.ukuran_ml,
               pu.nama_parfum, pu.status_verifikasi, pu.sisa_volume_ml
          INTO v_id_produk, v_ukuran_ml,
               v_nama_parfum, v_status_verifikasi, v_sisa_volume
          FROM varian_decant vd
          JOIN produk_utuh pu ON pu.id_produk_utuh = vd.id_produk_utuh
         WHERE vd.id_varian = NEW.id_varian
           FOR UPDATE OF pu;

        IF v_status_verifikasi <> 'Terverifikasi' THEN
            RAISE EXCEPTION
                'Gerbang Verifikasi: Varian decant (ID %) dari produk "%" tidak boleh dipesan karena produk belum terverifikasi.',
                NEW.id_varian, v_nama_parfum;
        END IF;

        v_total_ml := v_ukuran_ml * NEW.jumlah_pesanan;

        IF v_total_ml > v_sisa_volume THEN
            RAISE EXCEPTION
                'Stok volume tidak mencukupi untuk produk "%" (ID %): dibutuhkan % ml, sisa tersedia hanya % ml.',
                v_nama_parfum, v_id_produk, v_total_ml, v_sisa_volume;
        END IF;

        UPDATE produk_utuh
           SET sisa_volume_ml = sisa_volume_ml - v_total_ml
         WHERE id_produk_utuh = v_id_produk;

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        SELECT status_pesanan
          INTO v_status_pesanan
          FROM pesanan
         WHERE id_pesanan = OLD.id_pesanan;

        IF FOUND AND v_status_pesanan <> 'Dibatalkan' THEN
            SELECT vd.id_produk_utuh, vd.ukuran_ml, pu.volume_asli_ml, pu.sisa_volume_ml
              INTO v_old_id_produk, v_old_ukuran_ml, v_volume_asli, v_sisa_volume
              FROM varian_decant vd
              JOIN produk_utuh pu ON pu.id_produk_utuh = vd.id_produk_utuh
             WHERE vd.id_varian = OLD.id_varian
               FOR UPDATE OF pu;

            v_old_total_ml := v_old_ukuran_ml * OLD.jumlah_pesanan;

            UPDATE produk_utuh
               SET sisa_volume_ml = LEAST(v_volume_asli, sisa_volume_ml + v_old_total_ml)
             WHERE id_produk_utuh = v_old_id_produk;
        END IF;

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: detail_pesanan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detail_pesanan (
    id_pesanan integer NOT NULL,
    id_varian integer NOT NULL,
    jumlah_pesanan smallint NOT NULL,
    subtotal_harga numeric(11,0) NOT NULL,
    CONSTRAINT chk_detail_jumlah_pesanan CHECK ((jumlah_pesanan > 0)),
    CONSTRAINT chk_detail_subtotal_harga CHECK ((subtotal_harga > (0)::numeric))
);


--
-- Name: marketplace_resmi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.marketplace_resmi (
    m_id_sumber integer NOT NULL,
    keterangan_verifikasi character varying(200) NOT NULL,
    kondisi_awal character varying(150)
);


--
-- Name: pelanggan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pelanggan (
    id_pelanggan integer NOT NULL,
    nama_pelanggan character varying(60) NOT NULL,
    nomor_hp character varying(15) NOT NULL,
    alamat character varying(200) NOT NULL,
    email character varying(80)
);


--
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pelanggan_id_pelanggan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pelanggan_id_pelanggan_seq OWNED BY public.pelanggan.id_pelanggan;


--
-- Name: pembayaran; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pembayaran (
    id_pembayaran integer NOT NULL,
    tanggal_pembayaran timestamp without time zone,
    metode_pembayaran character varying(15) NOT NULL,
    status_pembayaran character varying(10) DEFAULT 'Pending'::character varying NOT NULL,
    id_pesanan integer NOT NULL,
    CONSTRAINT chk_pembayaran_metode CHECK (((metode_pembayaran)::text = ANY ((ARRAY['Transfer Bank'::character varying, 'E-Wallet'::character varying, 'COD'::character varying])::text[]))),
    CONSTRAINT chk_pembayaran_status CHECK (((status_pembayaran)::text = ANY ((ARRAY['Pending'::character varying, 'Lunas'::character varying])::text[])))
);


--
-- Name: pembayaran_id_pembayaran_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pembayaran_id_pembayaran_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pembayaran_id_pembayaran_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pembayaran_id_pembayaran_seq OWNED BY public.pembayaran.id_pembayaran;


--
-- Name: pemilik_usaha; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pemilik_usaha (
    id_pemilik integer NOT NULL,
    nama_pemilik character varying(60) NOT NULL,
    nomor_hp character varying(15) NOT NULL,
    alamat character varying(200) NOT NULL,
    email character varying(80) NOT NULL,
    password_hash character varying(60) NOT NULL
);


--
-- Name: pemilik_usaha_id_pemilik_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pemilik_usaha_id_pemilik_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pemilik_usaha_id_pemilik_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pemilik_usaha_id_pemilik_seq OWNED BY public.pemilik_usaha.id_pemilik;


--
-- Name: pengiriman; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pengiriman (
    id_pengiriman integer NOT NULL,
    tanggal_pengiriman timestamp without time zone,
    kurir character varying(30) NOT NULL,
    nomor_resi character varying(35),
    status_pengiriman character varying(20) DEFAULT 'Menunggu'::character varying NOT NULL,
    id_pesanan integer NOT NULL,
    CONSTRAINT chk_pengiriman_status CHECK (((status_pengiriman)::text = ANY ((ARRAY['Menunggu'::character varying, 'Dalam Perjalanan'::character varying, 'Terkirim'::character varying, 'Retur'::character varying])::text[])))
);


--
-- Name: pengiriman_id_pengiriman_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pengiriman_id_pengiriman_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pengiriman_id_pengiriman_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pengiriman_id_pengiriman_seq OWNED BY public.pengiriman.id_pengiriman;


--
-- Name: pesanan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pesanan (
    id_pesanan integer NOT NULL,
    tanggal_pesanan timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    status_pesanan character varying(20) DEFAULT 'Menunggu Konfirmasi'::character varying NOT NULL,
    id_pelanggan integer NOT NULL,
    id_toko_online integer NOT NULL,
    id_staff integer NOT NULL,
    CONSTRAINT chk_pesanan_status CHECK (((status_pesanan)::text = ANY ((ARRAY['Menunggu Konfirmasi'::character varying, 'Diproses'::character varying, 'Dikirim'::character varying, 'Selesai'::character varying, 'Dibatalkan'::character varying])::text[])))
);


--
-- Name: pesanan_id_pesanan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pesanan_id_pesanan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pesanan_id_pesanan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pesanan_id_pesanan_seq OWNED BY public.pesanan.id_pesanan;


--
-- Name: produk_utuh; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.produk_utuh (
    id_produk_utuh integer NOT NULL,
    nama_parfum character varying(80) NOT NULL,
    merk character varying(50) NOT NULL,
    volume_asli_ml smallint NOT NULL,
    sisa_volume_ml smallint NOT NULL,
    harga_beli numeric(10,0) NOT NULL,
    tanggal_beli date DEFAULT CURRENT_DATE NOT NULL,
    status_verifikasi character varying(20) DEFAULT 'Belum Terverifikasi'::character varying NOT NULL,
    id_staff integer NOT NULL,
    id_sumber integer NOT NULL,
    CONSTRAINT chk_produk_harga_beli CHECK ((harga_beli > (0)::numeric)),
    CONSTRAINT chk_produk_sisa_volume CHECK (((sisa_volume_ml >= 0) AND (sisa_volume_ml <= volume_asli_ml))),
    CONSTRAINT chk_produk_status_verifikasi CHECK (((status_verifikasi)::text = ANY ((ARRAY['Belum Terverifikasi'::character varying, 'Terverifikasi'::character varying])::text[]))),
    CONSTRAINT chk_produk_volume_asli CHECK ((volume_asli_ml > 0))
);


--
-- Name: produk_utuh_id_produk_utuh_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.produk_utuh_id_produk_utuh_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: produk_utuh_id_produk_utuh_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.produk_utuh_id_produk_utuh_seq OWNED BY public.produk_utuh.id_produk_utuh;


--
-- Name: secondhand; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.secondhand (
    s_id_sumber integer NOT NULL,
    keterangan_verifikasi character varying(200) NOT NULL,
    kondisi_awal character varying(150) NOT NULL,
    CONSTRAINT chk_secondhand_kondisi_tidak_kosong CHECK ((btrim((kondisi_awal)::text) <> ''::text))
);


--
-- Name: staff; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff (
    id_staff integer NOT NULL,
    nama_staff character varying(60) NOT NULL,
    nomor_hp character varying(15) NOT NULL,
    alamat character varying(200) NOT NULL,
    email character varying(80) NOT NULL,
    password_hash character varying(60) NOT NULL,
    jabatan character varying(10) NOT NULL,
    gaji numeric(10,0) NOT NULL,
    id_manager integer,
    CONSTRAINT chk_manajer_tanpa_atasan CHECK ((((jabatan)::text <> 'Manajer'::text) OR (id_manager IS NULL))),
    CONSTRAINT chk_staff_bukan_manager_sendiri CHECK (((id_manager IS NULL) OR (id_manager <> id_staff))),
    CONSTRAINT chk_staff_gaji CHECK ((gaji > (0)::numeric)),
    CONSTRAINT chk_staff_jabatan CHECK (((jabatan)::text = ANY ((ARRAY['Manajer'::character varying, 'Supplier'::character varying, 'Marketing'::character varying])::text[])))
);


--
-- Name: staff_id_staff_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.staff_id_staff_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: staff_id_staff_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.staff_id_staff_seq OWNED BY public.staff.id_staff;


--
-- Name: sumber_pengadaan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sumber_pengadaan (
    id_sumber integer NOT NULL,
    nama_sumber character varying(80) NOT NULL,
    jenis_pengadaan character varying(20) NOT NULL,
    CONSTRAINT chk_jenis_pengadaan CHECK (((jenis_pengadaan)::text = ANY ((ARRAY['Marketplace Resmi'::character varying, 'Second Hand'::character varying])::text[])))
);


--
-- Name: sumber_pengadaan_id_sumber_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sumber_pengadaan_id_sumber_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sumber_pengadaan_id_sumber_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sumber_pengadaan_id_sumber_seq OWNED BY public.sumber_pengadaan.id_sumber;


--
-- Name: toko_online; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.toko_online (
    id_toko_online integer NOT NULL,
    nama_toko character varying(60) NOT NULL,
    platform character varying(10) NOT NULL,
    deskripsi_toko character varying(200),
    id_pemilik integer NOT NULL,
    id_staff_marketing integer NOT NULL,
    CONSTRAINT chk_toko_platform CHECK (((platform)::text = ANY ((ARRAY['Shopee'::character varying, 'Tokopedia'::character varying])::text[])))
);


--
-- Name: toko_online_id_toko_online_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.toko_online_id_toko_online_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: toko_online_id_toko_online_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.toko_online_id_toko_online_seq OWNED BY public.toko_online.id_toko_online;


--
-- Name: toko_shopee; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.toko_shopee (
    s_id_toko_online integer NOT NULL,
    url_toko character varying(120) NOT NULL
);


--
-- Name: toko_tokopedia; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.toko_tokopedia (
    t_id_toko_online integer NOT NULL,
    url_toko character varying(120) NOT NULL
);


--
-- Name: varian_decant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.varian_decant (
    id_varian integer NOT NULL,
    id_produk_utuh integer NOT NULL,
    ukuran_ml smallint NOT NULL,
    harga_jual numeric(9,0) NOT NULL,
    CONSTRAINT chk_varian_harga_jual CHECK ((harga_jual > (0)::numeric)),
    CONSTRAINT chk_varian_ukuran_ml CHECK ((ukuran_ml = ANY (ARRAY[2, 5, 10])))
);


--
-- Name: v_antrean_racik; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_antrean_racik AS
 SELECT pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    vd.id_varian,
    vd.ukuran_ml,
    pu.sisa_volume_ml,
    (count(DISTINCT p.id_pesanan))::integer AS jumlah_pesanan_diproses,
    (sum(dp.jumlah_pesanan))::integer AS total_botol_decant,
    (sum((dp.jumlah_pesanan * vd.ukuran_ml)))::integer AS total_ml_diracik,
    string_agg(DISTINCT ('#'::text || (p.id_pesanan)::text), ', '::text ORDER BY ('#'::text || (p.id_pesanan)::text)) AS daftar_id_pesanan,
    min(p.tanggal_pesanan) AS pesanan_tertua
   FROM (((public.pesanan p
     JOIN public.detail_pesanan dp ON ((dp.id_pesanan = p.id_pesanan)))
     JOIN public.varian_decant vd ON ((vd.id_varian = dp.id_varian)))
     JOIN public.produk_utuh pu ON ((pu.id_produk_utuh = vd.id_produk_utuh)))
  WHERE ((p.status_pesanan)::text = 'Diproses'::text)
  GROUP BY pu.id_produk_utuh, pu.nama_parfum, pu.merk, vd.id_varian, vd.ukuran_ml, pu.sisa_volume_ml
  ORDER BY ((sum((dp.jumlah_pesanan * vd.ukuran_ml)))::integer) DESC, pu.nama_parfum, vd.ukuran_ml;


--
-- Name: v_dead_stock; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_dead_stock AS
 WITH penjualan_terakhir AS (
         SELECT vd.id_produk_utuh,
            max(p.tanggal_pesanan) AS terakhir_terjual
           FROM ((public.varian_decant vd
             JOIN public.detail_pesanan dp ON ((dp.id_varian = vd.id_varian)))
             JOIN public.pesanan p ON ((p.id_pesanan = dp.id_pesanan)))
          WHERE ((p.status_pesanan)::text <> 'Dibatalkan'::text)
          GROUP BY vd.id_produk_utuh
        )
 SELECT pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    pu.volume_asli_ml,
    pu.sisa_volume_ml,
    round((((pu.sisa_volume_ml)::numeric / (pu.volume_asli_ml)::numeric) * (100)::numeric), 2) AS persentase_sisa,
    pu.harga_beli,
    pu.tanggal_beli,
    sp.nama_sumber,
    sp.jenis_pengadaan,
    pt.terakhir_terjual,
        CASE
            WHEN (pt.terakhir_terjual IS NOT NULL) THEN (EXTRACT(day FROM (now() - (pt.terakhir_terjual)::timestamp with time zone)))::integer
            ELSE (CURRENT_DATE - pu.tanggal_beli)
        END AS hari_tanpa_penjualan
   FROM ((public.produk_utuh pu
     JOIN public.sumber_pengadaan sp ON ((sp.id_sumber = pu.id_sumber)))
     LEFT JOIN penjualan_terakhir pt ON ((pt.id_produk_utuh = pu.id_produk_utuh)))
  WHERE (((pu.status_verifikasi)::text = 'Terverifikasi'::text) AND (pu.sisa_volume_ml > 0) AND ((pt.terakhir_terjual IS NULL) OR (pt.terakhir_terjual < (now() - '14 days'::interval))))
  ORDER BY
        CASE
            WHEN (pt.terakhir_terjual IS NOT NULL) THEN (EXTRACT(day FROM (now() - (pt.terakhir_terjual)::timestamp with time zone)))::integer
            ELSE (CURRENT_DATE - pu.tanggal_beli)
        END DESC, pu.sisa_volume_ml DESC;


--
-- Name: v_profil_pelanggan; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_profil_pelanggan AS
 WITH ringkasan_pesanan AS (
         SELECT p.id_pesanan,
            p.id_pelanggan,
            p.tanggal_pesanan,
            p.status_pesanan,
            t.nama_toko,
            t.platform,
            pb.metode_pembayaran,
            (COALESCE(sum(dp.subtotal_harga), (0)::numeric))::numeric(12,0) AS nilai_pesanan
           FROM (((public.pesanan p
             JOIN public.toko_online t ON ((t.id_toko_online = p.id_toko_online)))
             LEFT JOIN public.pembayaran pb ON ((pb.id_pesanan = p.id_pesanan)))
             LEFT JOIN public.detail_pesanan dp ON ((dp.id_pesanan = p.id_pesanan)))
          GROUP BY p.id_pesanan, p.id_pelanggan, p.tanggal_pesanan, p.status_pesanan, t.nama_toko, t.platform, pb.metode_pembayaran
        ), agregasi AS (
         SELECT pl.id_pelanggan,
            pl.nama_pelanggan,
            pl.nomor_hp,
            pl.alamat,
            pl.email,
            (count(rp.id_pesanan))::integer AS total_semua_order,
            (count(rp.id_pesanan) FILTER (WHERE ((rp.status_pesanan)::text = 'Selesai'::text)))::integer AS total_order_selesai,
            (count(rp.id_pesanan) FILTER (WHERE ((rp.status_pesanan)::text = ANY ((ARRAY['Menunggu Konfirmasi'::character varying, 'Diproses'::character varying, 'Dikirim'::character varying])::text[]))))::integer AS total_order_aktif,
            (COALESCE(sum(rp.nilai_pesanan) FILTER (WHERE ((rp.status_pesanan)::text = 'Selesai'::text)), (0)::numeric))::numeric(12,0) AS total_belanja_selesai,
            (COALESCE(sum(rp.nilai_pesanan) FILTER (WHERE ((rp.status_pesanan)::text <> 'Dibatalkan'::text)), (0)::numeric))::numeric(12,0) AS total_belanja_valid,
            string_agg(DISTINCT ((((rp.nama_toko)::text || ' ('::text) || (rp.platform)::text) || ')'::text), ', '::text ORDER BY ((((rp.nama_toko)::text || ' ('::text) || (rp.platform)::text) || ')'::text)) AS daftar_toko,
            (count(DISTINCT rp.platform))::integer AS jumlah_platform,
            (count(rp.id_pesanan) FILTER (WHERE (((rp.status_pesanan)::text = 'Dibatalkan'::text) AND ((rp.metode_pembayaran)::text = 'COD'::text))))::integer AS jumlah_batal_cod,
            max(rp.tanggal_pesanan) AS transaksi_terakhir
           FROM (public.pelanggan pl
             LEFT JOIN ringkasan_pesanan rp ON ((rp.id_pelanggan = pl.id_pelanggan)))
          GROUP BY pl.id_pelanggan, pl.nama_pelanggan, pl.nomor_hp, pl.alamat, pl.email
        )
 SELECT id_pelanggan,
    nama_pelanggan,
    nomor_hp,
    alamat,
    email,
    total_semua_order,
    total_order_selesai,
    total_order_aktif,
    total_belanja_selesai,
    total_belanja_valid,
    daftar_toko,
    jumlah_platform,
    (total_order_selesai >= 2) AS is_repeat_buyer,
        CASE
            WHEN (total_order_selesai >= 2) THEN 'Repeat Buyer'::text
            WHEN (total_order_selesai = 1) THEN 'Pelanggan Baru'::text
            ELSE 'Belum Selesai'::text
        END AS status_pelanggan,
    jumlah_batal_cod,
        CASE
            WHEN (jumlah_batal_cod >= 2) THEN 'Risiko Tinggi COD'::text
            WHEN (jumlah_batal_cod = 1) THEN 'Perlu Pengawasan COD'::text
            ELSE 'Aman'::text
        END AS indikator_risiko_cod,
    transaksi_terakhir
   FROM agregasi
  ORDER BY total_order_selesai DESC, total_belanja_selesai DESC, id_pelanggan;


--
-- Name: v_profit_per_botol; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_profit_per_botol AS
 WITH omzet_produk AS (
         SELECT vd.id_produk_utuh,
            (count(DISTINCT p.id_pesanan))::integer AS jumlah_transaksi,
            (COALESCE(sum(dp.jumlah_pesanan), (0)::bigint))::integer AS total_unit_terjual,
            (COALESCE(sum((dp.jumlah_pesanan * vd.ukuran_ml)), (0)::bigint))::integer AS volume_terjual_ml,
            (COALESCE(sum(dp.subtotal_harga), (0)::numeric))::numeric(12,0) AS total_omzet
           FROM ((public.varian_decant vd
             JOIN public.detail_pesanan dp ON ((dp.id_varian = vd.id_varian)))
             JOIN public.pesanan p ON ((p.id_pesanan = dp.id_pesanan)))
          WHERE ((p.status_pesanan)::text <> 'Dibatalkan'::text)
          GROUP BY vd.id_produk_utuh
        )
 SELECT pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    pu.tanggal_beli,
    pu.status_verifikasi,
    sp.nama_sumber,
    sp.jenis_pengadaan,
    pu.volume_asli_ml,
    pu.sisa_volume_ml,
    COALESCE(op.volume_terjual_ml, 0) AS volume_terjual_ml,
    COALESCE(op.total_unit_terjual, 0) AS total_unit_terjual,
    COALESCE(op.jumlah_transaksi, 0) AS jumlah_transaksi,
    pu.harga_beli,
    (COALESCE(op.total_omzet, (0)::numeric))::numeric(12,0) AS total_omzet,
    ((COALESCE(op.total_omzet, (0)::numeric) - pu.harga_beli))::numeric(12,0) AS estimasi_profit_rugi,
    round(((COALESCE(op.total_omzet, (0)::numeric) / pu.harga_beli) * (100)::numeric), 2) AS persen_balik_modal,
        CASE
            WHEN (COALESCE(op.total_omzet, (0)::numeric) >= pu.harga_beli) THEN 'Balik Modal (Profit)'::text
            ELSE 'Belum Balik Modal'::text
        END AS status_balik_modal
   FROM ((public.produk_utuh pu
     JOIN public.sumber_pengadaan sp ON ((sp.id_sumber = pu.id_sumber)))
     LEFT JOIN omzet_produk op ON ((op.id_produk_utuh = pu.id_produk_utuh)))
  ORDER BY (round(((COALESCE(op.total_omzet, (0)::numeric) / pu.harga_beli) * (100)::numeric), 2)) DESC, (((COALESCE(op.total_omzet, (0)::numeric) - pu.harga_beli))::numeric(12,0)) DESC;


--
-- Name: v_stok_kritis; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_stok_kritis AS
 SELECT pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    pu.volume_asli_ml,
    pu.sisa_volume_ml,
    round((((pu.sisa_volume_ml)::numeric / (pu.volume_asli_ml)::numeric) * (100)::numeric), 2) AS persentase_sisa,
        CASE
            WHEN (pu.sisa_volume_ml < 15) THEN 'Kritis'::text
            WHEN (pu.sisa_volume_ml < 30) THEN 'Menipis'::text
            ELSE 'Aman'::text
        END AS status_alert,
    pu.status_verifikasi,
    pu.harga_beli,
    pu.tanggal_beli,
    sp.id_sumber,
    sp.nama_sumber,
    sp.jenis_pengadaan,
    COALESCE(mr.keterangan_verifikasi, sh.keterangan_verifikasi) AS keterangan_verifikasi,
    COALESCE(mr.kondisi_awal, sh.kondisi_awal) AS kondisi_awal,
    st.nama_staff AS nama_staff_pengadaan
   FROM ((((public.produk_utuh pu
     JOIN public.sumber_pengadaan sp ON ((sp.id_sumber = pu.id_sumber)))
     LEFT JOIN public.marketplace_resmi mr ON ((mr.m_id_sumber = sp.id_sumber)))
     LEFT JOIN public.secondhand sh ON ((sh.s_id_sumber = sp.id_sumber)))
     JOIN public.staff st ON ((st.id_staff = pu.id_staff)))
  ORDER BY
        CASE
            WHEN (pu.sisa_volume_ml < 15) THEN 1
            WHEN (pu.sisa_volume_ml < 30) THEN 2
            ELSE 3
        END, pu.sisa_volume_ml, pu.id_produk_utuh;


--
-- Name: v_top_movers_mingguan; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_top_movers_mingguan AS
 WITH agg AS (
         SELECT pu.nama_parfum,
            pu.merk,
            vd.ukuran_ml,
            (COALESCE(sum(dp.jumlah_pesanan) FILTER (WHERE (p.tanggal_pesanan >= (now() - '7 days'::interval))), (0)::bigint))::integer AS unit_7_hari_terakhir,
            (COALESCE(sum((dp.jumlah_pesanan * vd.ukuran_ml)) FILTER (WHERE (p.tanggal_pesanan >= (now() - '7 days'::interval))), (0)::bigint))::integer AS total_ml_7_hari_terakhir,
            (COALESCE(sum(dp.subtotal_harga) FILTER (WHERE (p.tanggal_pesanan >= (now() - '7 days'::interval))), (0)::numeric))::numeric(12,0) AS omzet_7_hari_terakhir,
            (COALESCE(sum(dp.jumlah_pesanan) FILTER (WHERE ((p.tanggal_pesanan >= (now() - '14 days'::interval)) AND (p.tanggal_pesanan < (now() - '7 days'::interval)))), (0)::bigint))::integer AS unit_7_hari_sebelumnya,
            (COALESCE(sum((dp.jumlah_pesanan * vd.ukuran_ml)) FILTER (WHERE ((p.tanggal_pesanan >= (now() - '14 days'::interval)) AND (p.tanggal_pesanan < (now() - '7 days'::interval)))), (0)::bigint))::integer AS total_ml_7_hari_sebelumnya,
            (COALESCE(sum(dp.subtotal_harga) FILTER (WHERE ((p.tanggal_pesanan >= (now() - '14 days'::interval)) AND (p.tanggal_pesanan < (now() - '7 days'::interval)))), (0)::numeric))::numeric(12,0) AS omzet_7_hari_sebelumnya
           FROM (((public.detail_pesanan dp
             JOIN public.pesanan p ON ((p.id_pesanan = dp.id_pesanan)))
             JOIN public.varian_decant vd ON ((vd.id_varian = dp.id_varian)))
             JOIN public.produk_utuh pu ON ((pu.id_produk_utuh = vd.id_produk_utuh)))
          WHERE (((p.status_pesanan)::text <> 'Dibatalkan'::text) AND (p.tanggal_pesanan >= (now() - '14 days'::interval)))
          GROUP BY pu.nama_parfum, pu.merk, vd.ukuran_ml
        )
 SELECT nama_parfum,
    merk,
    ukuran_ml,
    unit_7_hari_terakhir,
    total_ml_7_hari_terakhir,
    omzet_7_hari_terakhir,
    unit_7_hari_sebelumnya,
    total_ml_7_hari_sebelumnya,
    omzet_7_hari_sebelumnya,
    (unit_7_hari_terakhir - unit_7_hari_sebelumnya) AS selisih_unit,
    (omzet_7_hari_terakhir - omzet_7_hari_sebelumnya) AS selisih_omzet,
        CASE
            WHEN (omzet_7_hari_sebelumnya > (0)::numeric) THEN round((((omzet_7_hari_terakhir - omzet_7_hari_sebelumnya) / omzet_7_hari_sebelumnya) * (100)::numeric), 2)
            WHEN (omzet_7_hari_terakhir > (0)::numeric) THEN 100.00
            ELSE 0.00
        END AS pertumbuhan_omzet_persen,
    (unit_7_hari_terakhir + unit_7_hari_sebelumnya) AS total_unit_14_hari,
    (total_ml_7_hari_terakhir + total_ml_7_hari_sebelumnya) AS total_ml_14_hari,
    (omzet_7_hari_terakhir + omzet_7_hari_sebelumnya) AS total_omzet_14_hari
   FROM agg
  ORDER BY omzet_7_hari_terakhir DESC, unit_7_hari_terakhir DESC, nama_parfum;


--
-- Name: varian_decant_id_varian_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.varian_decant_id_varian_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: varian_decant_id_varian_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.varian_decant_id_varian_seq OWNED BY public.varian_decant.id_varian;


--
-- Name: pelanggan id_pelanggan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan ALTER COLUMN id_pelanggan SET DEFAULT nextval('public.pelanggan_id_pelanggan_seq'::regclass);


--
-- Name: pembayaran id_pembayaran; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembayaran ALTER COLUMN id_pembayaran SET DEFAULT nextval('public.pembayaran_id_pembayaran_seq'::regclass);


--
-- Name: pemilik_usaha id_pemilik; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pemilik_usaha ALTER COLUMN id_pemilik SET DEFAULT nextval('public.pemilik_usaha_id_pemilik_seq'::regclass);


--
-- Name: pengiriman id_pengiriman; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengiriman ALTER COLUMN id_pengiriman SET DEFAULT nextval('public.pengiriman_id_pengiriman_seq'::regclass);


--
-- Name: pesanan id_pesanan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan ALTER COLUMN id_pesanan SET DEFAULT nextval('public.pesanan_id_pesanan_seq'::regclass);


--
-- Name: produk_utuh id_produk_utuh; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk_utuh ALTER COLUMN id_produk_utuh SET DEFAULT nextval('public.produk_utuh_id_produk_utuh_seq'::regclass);


--
-- Name: staff id_staff; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff ALTER COLUMN id_staff SET DEFAULT nextval('public.staff_id_staff_seq'::regclass);


--
-- Name: sumber_pengadaan id_sumber; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sumber_pengadaan ALTER COLUMN id_sumber SET DEFAULT nextval('public.sumber_pengadaan_id_sumber_seq'::regclass);


--
-- Name: toko_online id_toko_online; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_online ALTER COLUMN id_toko_online SET DEFAULT nextval('public.toko_online_id_toko_online_seq'::regclass);


--
-- Name: varian_decant id_varian; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.varian_decant ALTER COLUMN id_varian SET DEFAULT nextval('public.varian_decant_id_varian_seq'::regclass);


--
-- Data for Name: detail_pesanan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.detail_pesanan (id_pesanan, id_varian, jumlah_pesanan, subtotal_harga) FROM stdin;
1	3	2	530000
1	5	2	330000
2	9	2	1080000
2	11	2	670000
3	6	2	610000
3	2	2	290000
4	14	3	390000
4	12	1	640000
5	2	1	145000
5	8	2	570000
6	10	3	435000
6	15	1	240000
7	1	2	130000
7	7	2	250000
8	12	1	640000
\.


--
-- Data for Name: marketplace_resmi; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.marketplace_resmi (m_id_sumber, keterangan_verifikasi, kondisi_awal) FROM stdin;
1	Invoice resmi C&F, segel BPOM utuh, batch code terverifikasi	\N
\.


--
-- Data for Name: pelanggan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pelanggan (id_pelanggan, nama_pelanggan, nomor_hp, alamat, email) FROM stdin;
1	Andi Wijaya	081311110001	Jl. Sudirman Kav. 21, Jakarta Pusat	andi.wijaya@gmail.com
2	Clarissa Tanuwijaya	081311110002	Cluster Menteng Park No. 9, Jakarta Pusat	clarissa.tan@gmail.com
3	Budi Santoso	081311110003	Jl. Dago Pakar Barat No. 14, Bandung	budi.santoso@yahoo.com
4	Dewi Anggraini	081311110004	Jl. Darmo Permai Selatan No. 30, Surabaya	dewi.anggraini@gmail.com
5	Reza Pahlevi	081311110005	Jl. Kaliurang Km 7, Sleman, Yogyakarta	reza.pahlevi@gmail.com
6	Putri Rahmawati	081311110006	Jl. Pajajaran Indah No. 5, Bogor	putri.rahma@gmail.com
\.


--
-- Data for Name: pembayaran; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pembayaran (id_pembayaran, tanggal_pembayaran, metode_pembayaran, status_pembayaran, id_pesanan) FROM stdin;
1	2026-12-01 19:04:55.964029	Transfer Bank	Lunas	1
2	2026-12-02 18:04:55.964029	E-Wallet	Lunas	2
3	2026-12-03 20:04:55.964029	Transfer Bank	Lunas	3
4	2026-12-04 17:04:55.964029	E-Wallet	Lunas	4
5	2026-12-05 18:04:55.964029	Transfer Bank	Lunas	5
6	2026-12-06 19:04:55.964029	E-Wallet	Lunas	6
7	\N	COD	Pending	7
8	\N	COD	Pending	8
\.


--
-- Data for Name: pemilik_usaha; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pemilik_usaha (id_pemilik, nama_pemilik, nomor_hp, alamat, email, password_hash) FROM stdin;
1	Anggito Abimanyu	081110002201	Jl. Kemang Raya No. 45, Jakarta Selatan	pemilik@rbfragrance.id	$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi
\.


--
-- Data for Name: pengiriman; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pengiriman (id_pengiriman, tanggal_pengiriman, kurir, nomor_resi, status_pengiriman, id_pesanan) FROM stdin;
1	2026-12-02 01:04:55.964029	JNE YES	JNE2026000101	Terkirim	1
2	2026-12-02 23:04:55.964029	SiCepat BEST	SCP2026000102	Terkirim	2
3	2026-12-04 01:04:55.964029	J&T Express	JNT2026000103	Terkirim	3
4	2026-12-04 23:04:55.964029	AnterAja	ANT2026000104	Terkirim	4
5	2026-12-06 01:04:55.964029	JNE Reguler	JNE2026000105	Dalam Perjalanan	5
6	\N	SiCepat Reg	\N	Menunggu	6
7	\N	J&T Express	\N	Menunggu	7
8	\N	J&T COD	\N	Retur	8
\.


--
-- Data for Name: pesanan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pesanan (id_pesanan, tanggal_pesanan, status_pesanan, id_pelanggan, id_toko_online, id_staff) FROM stdin;
7	2026-12-07 16:04:55.964029	Menunggu Konfirmasi	1	1	4
8	2026-12-03 15:04:55.964029	Dibatalkan	3	2	5
6	2026-12-06 18:04:55.964029	Diproses	6	2	5
5	2026-12-05 17:04:55.964029	Dikirim	5	1	4
1	2026-12-01 18:04:55.964029	Selesai	1	1	4
2	2026-12-02 17:04:55.964029	Selesai	2	2	5
3	2026-12-03 19:04:55.964029	Selesai	3	1	4
4	2026-12-04 16:04:55.964029	Selesai	4	2	5
\.


--
-- Data for Name: produk_utuh; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.produk_utuh (id_produk_utuh, nama_parfum, merk, volume_asli_ml, sisa_volume_ml, harga_beli, tanggal_beli, status_verifikasi, id_staff, id_sumber) FROM stdin;
6	Initio Oud for Greatness	Initio	90	90	3950000	2026-12-05	Belum Terverifikasi	3	2
2	Bleu de Chanel EDP	Chanel	50	20	1450000	2026-11-28	Terverifikasi	2	1
5	YSL Y EDP	Yves Saint Laurent	100	75	1750000	2026-12-01	Terverifikasi	2	1
1	Dior Sauvage EDP	Dior	50	11	1150000	2026-11-27	Terverifikasi	2	1
3	Creed Aventus	Creed	100	66	3800000	2026-11-29	Terverifikasi	3	2
4	MFK Baccarat Rouge 540 EDP	Maison Francis Kurkdjian	70	44	3450000	2026-11-30	Terverifikasi	3	2
\.


--
-- Data for Name: secondhand; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.secondhand (s_id_sumber, keterangan_verifikasi, kondisi_awal) FROM stdin;
2	Verifikasi batch code, cek nozzle, berat botol, dan aroma pembanding	Pre-loved 98% full, box original lengkap
\.


--
-- Data for Name: staff; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.staff (id_staff, nama_staff, nomor_hp, alamat, email, password_hash, jabatan, gaji, id_manager) FROM stdin;
1	William Jonathan	081210003301	Jl. Tebet Barat Dalam No. 12, Jakarta Selatan	manajer@rbfragrance.id	$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi	Manajer	9500000	\N
2	Abiyyu Daffa	081210003302	Jl. Rawamangun Muka No. 8, Jakarta Timur	supplier1@rbfragrance.id	$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi	Supplier	5800000	1
3	Fajar Nugroho	081210003303	Jl. Margonda Raya No. 102, Depok	supplier2@rbfragrance.id	$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi	Supplier	5500000	1
4	Arief Adhi Wicaksono	081210003304	Jl. Bintaro Utama Blok E2, Tangerang Selatan	marketing1@rbfragrance.id	$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi	Marketing	6200000	1
5	Bagas Saputra	081210003305	Jl. Kalibata Selatan No. 27, Jakarta Selatan	marketing2@rbfragrance.id	$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi	Marketing	6000000	1
\.


--
-- Data for Name: sumber_pengadaan; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.sumber_pengadaan (id_sumber, nama_sumber, jenis_pengadaan) FROM stdin;
1	C&F Perfumery Official Store	Marketplace Resmi
2	Komunitas Fraghead Indonesia (Pre-loved)	Second Hand
\.


--
-- Data for Name: toko_online; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.toko_online (id_toko_online, nama_toko, platform, deskripsi_toko, id_pemilik, id_staff_marketing) FROM stdin;
1	RbFragrance Official Shopee	Shopee	Toko resmi decant parfum designer & niche di Shopee	1	4
2	RbFragrance Official Tokopedia	Tokopedia	Toko resmi decant parfum designer & niche di Tokopedia	1	5
\.


--
-- Data for Name: toko_shopee; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.toko_shopee (s_id_toko_online, url_toko) FROM stdin;
1	https://shopee.co.id/rbfragrance.official
\.


--
-- Data for Name: toko_tokopedia; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.toko_tokopedia (t_id_toko_online, url_toko) FROM stdin;
2	https://www.tokopedia.com/rbfragrance-official
\.


--
-- Data for Name: varian_decant; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.varian_decant (id_varian, id_produk_utuh, ukuran_ml, harga_jual) FROM stdin;
1	1	2	65000
2	1	5	145000
3	1	10	265000
4	2	2	75000
5	2	5	165000
6	2	10	305000
7	3	2	125000
8	3	5	285000
9	3	10	540000
10	4	2	145000
11	4	5	335000
12	4	10	640000
13	5	2	58000
14	5	5	130000
15	5	10	240000
\.


--
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pelanggan_id_pelanggan_seq', 6, true);


--
-- Name: pembayaran_id_pembayaran_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pembayaran_id_pembayaran_seq', 8, true);


--
-- Name: pemilik_usaha_id_pemilik_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pemilik_usaha_id_pemilik_seq', 1, true);


--
-- Name: pengiriman_id_pengiriman_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pengiriman_id_pengiriman_seq', 8, true);


--
-- Name: pesanan_id_pesanan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pesanan_id_pesanan_seq', 8, true);


--
-- Name: produk_utuh_id_produk_utuh_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.produk_utuh_id_produk_utuh_seq', 6, true);


--
-- Name: staff_id_staff_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.staff_id_staff_seq', 5, true);


--
-- Name: sumber_pengadaan_id_sumber_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sumber_pengadaan_id_sumber_seq', 2, true);


--
-- Name: toko_online_id_toko_online_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.toko_online_id_toko_online_seq', 2, true);


--
-- Name: varian_decant_id_varian_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.varian_decant_id_varian_seq', 15, true);


--
-- Name: detail_pesanan detail_pesanan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT detail_pesanan_pkey PRIMARY KEY (id_pesanan, id_varian);


--
-- Name: marketplace_resmi marketplace_resmi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.marketplace_resmi
    ADD CONSTRAINT marketplace_resmi_pkey PRIMARY KEY (m_id_sumber);


--
-- Name: pelanggan pelanggan_nomor_hp_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan
    ADD CONSTRAINT pelanggan_nomor_hp_key UNIQUE (nomor_hp);


--
-- Name: pelanggan pelanggan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan
    ADD CONSTRAINT pelanggan_pkey PRIMARY KEY (id_pelanggan);


--
-- Name: pembayaran pembayaran_id_pesanan_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembayaran
    ADD CONSTRAINT pembayaran_id_pesanan_key UNIQUE (id_pesanan);


--
-- Name: pembayaran pembayaran_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembayaran
    ADD CONSTRAINT pembayaran_pkey PRIMARY KEY (id_pembayaran);


--
-- Name: pemilik_usaha pemilik_usaha_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pemilik_usaha
    ADD CONSTRAINT pemilik_usaha_email_key UNIQUE (email);


--
-- Name: pemilik_usaha pemilik_usaha_nomor_hp_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pemilik_usaha
    ADD CONSTRAINT pemilik_usaha_nomor_hp_key UNIQUE (nomor_hp);


--
-- Name: pemilik_usaha pemilik_usaha_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pemilik_usaha
    ADD CONSTRAINT pemilik_usaha_pkey PRIMARY KEY (id_pemilik);


--
-- Name: pengiriman pengiriman_id_pesanan_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengiriman
    ADD CONSTRAINT pengiriman_id_pesanan_key UNIQUE (id_pesanan);


--
-- Name: pengiriman pengiriman_nomor_resi_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengiriman
    ADD CONSTRAINT pengiriman_nomor_resi_key UNIQUE (nomor_resi);


--
-- Name: pengiriman pengiriman_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengiriman
    ADD CONSTRAINT pengiriman_pkey PRIMARY KEY (id_pengiriman);


--
-- Name: pesanan pesanan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_pkey PRIMARY KEY (id_pesanan);


--
-- Name: produk_utuh produk_utuh_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk_utuh
    ADD CONSTRAINT produk_utuh_pkey PRIMARY KEY (id_produk_utuh);


--
-- Name: secondhand secondhand_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.secondhand
    ADD CONSTRAINT secondhand_pkey PRIMARY KEY (s_id_sumber);


--
-- Name: staff staff_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_email_key UNIQUE (email);


--
-- Name: staff staff_nomor_hp_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_nomor_hp_key UNIQUE (nomor_hp);


--
-- Name: staff staff_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_pkey PRIMARY KEY (id_staff);


--
-- Name: sumber_pengadaan sumber_pengadaan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sumber_pengadaan
    ADD CONSTRAINT sumber_pengadaan_pkey PRIMARY KEY (id_sumber);


--
-- Name: toko_online toko_online_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_online
    ADD CONSTRAINT toko_online_pkey PRIMARY KEY (id_toko_online);


--
-- Name: toko_shopee toko_shopee_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_shopee
    ADD CONSTRAINT toko_shopee_pkey PRIMARY KEY (s_id_toko_online);


--
-- Name: toko_shopee toko_shopee_url_toko_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_shopee
    ADD CONSTRAINT toko_shopee_url_toko_key UNIQUE (url_toko);


--
-- Name: toko_tokopedia toko_tokopedia_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_tokopedia
    ADD CONSTRAINT toko_tokopedia_pkey PRIMARY KEY (t_id_toko_online);


--
-- Name: toko_tokopedia toko_tokopedia_url_toko_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_tokopedia
    ADD CONSTRAINT toko_tokopedia_url_toko_key UNIQUE (url_toko);


--
-- Name: varian_decant uq_varian_produk_ukuran; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.varian_decant
    ADD CONSTRAINT uq_varian_produk_ukuran UNIQUE (id_produk_utuh, ukuran_ml);


--
-- Name: varian_decant varian_decant_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.varian_decant
    ADD CONSTRAINT varian_decant_pkey PRIMARY KEY (id_varian);


--
-- Name: idx_detail_varian; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_detail_varian ON public.detail_pesanan USING btree (id_varian);


--
-- Name: idx_pembayaran_status_metode; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pembayaran_status_metode ON public.pembayaran USING btree (status_pembayaran, metode_pembayaran);


--
-- Name: idx_pengiriman_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pengiriman_status ON public.pengiriman USING btree (status_pengiriman);


--
-- Name: idx_pesanan_pelanggan; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pesanan_pelanggan ON public.pesanan USING btree (id_pelanggan);


--
-- Name: idx_pesanan_tanggal_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pesanan_tanggal_status ON public.pesanan USING btree (tanggal_pesanan, status_pesanan);


--
-- Name: idx_pesanan_toko; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pesanan_toko ON public.pesanan USING btree (id_toko_online);


--
-- Name: idx_produk_staff; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_produk_staff ON public.produk_utuh USING btree (id_staff);


--
-- Name: idx_produk_sumber; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_produk_sumber ON public.produk_utuh USING btree (id_sumber);


--
-- Name: idx_produk_verifikasi_sisa; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_produk_verifikasi_sisa ON public.produk_utuh USING btree (status_verifikasi, sisa_volume_ml);


--
-- Name: idx_staff_manager; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_staff_manager ON public.staff USING btree (id_manager);


--
-- Name: idx_toko_marketing; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_toko_marketing ON public.toko_online USING btree (id_staff_marketing);


--
-- Name: idx_toko_pemilik; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_toko_pemilik ON public.toko_online USING btree (id_pemilik);


--
-- Name: idx_varian_produk; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_varian_produk ON public.varian_decant USING btree (id_produk_utuh);


--
-- Name: produk_utuh trg_cek_downgrade_verifikasi; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_cek_downgrade_verifikasi BEFORE UPDATE OF status_verifikasi ON public.produk_utuh FOR EACH ROW EXECUTE FUNCTION public.fn_cek_downgrade_verifikasi();


--
-- Name: varian_decant trg_cek_verifikasi_varian; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_cek_verifikasi_varian BEFORE INSERT OR UPDATE OF id_produk_utuh ON public.varian_decant FOR EACH ROW EXECUTE FUNCTION public.fn_cek_verifikasi_varian();


--
-- Name: pesanan trg_kembalikan_stok_pesanan_batal; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_kembalikan_stok_pesanan_batal AFTER UPDATE OF status_pesanan ON public.pesanan FOR EACH ROW EXECUTE FUNCTION public.fn_kembalikan_stok_pesanan_batal();


--
-- Name: staff trg_validasi_hierarki_staff; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validasi_hierarki_staff BEFORE INSERT OR UPDATE OF jabatan, id_manager ON public.staff FOR EACH ROW EXECUTE FUNCTION public.fn_validasi_hierarki_staff();


--
-- Name: marketplace_resmi trg_validasi_marketplace_resmi; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validasi_marketplace_resmi BEFORE INSERT OR UPDATE OF m_id_sumber ON public.marketplace_resmi FOR EACH ROW EXECUTE FUNCTION public.fn_validasi_marketplace_resmi();


--
-- Name: secondhand trg_validasi_secondhand; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validasi_secondhand BEFORE INSERT OR UPDATE OF s_id_sumber ON public.secondhand FOR EACH ROW EXECUTE FUNCTION public.fn_validasi_secondhand();


--
-- Name: pesanan trg_validasi_status_pesanan; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validasi_status_pesanan BEFORE INSERT OR UPDATE OF status_pesanan ON public.pesanan FOR EACH ROW EXECUTE FUNCTION public.fn_validasi_status_pesanan();


--
-- Name: toko_shopee trg_validasi_toko_shopee; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validasi_toko_shopee BEFORE INSERT OR UPDATE OF s_id_toko_online ON public.toko_shopee FOR EACH ROW EXECUTE FUNCTION public.fn_validasi_toko_shopee();


--
-- Name: toko_tokopedia trg_validasi_toko_tokopedia; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_validasi_toko_tokopedia BEFORE INSERT OR UPDATE OF t_id_toko_online ON public.toko_tokopedia FOR EACH ROW EXECUTE FUNCTION public.fn_validasi_toko_tokopedia();


--
-- Name: detail_pesanan trg_volume_ledger_detail_pesanan; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_volume_ledger_detail_pesanan BEFORE INSERT OR DELETE OR UPDATE ON public.detail_pesanan FOR EACH ROW EXECUTE FUNCTION public.fn_volume_ledger_detail_pesanan();


--
-- Name: detail_pesanan detail_pesanan_id_pesanan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT detail_pesanan_id_pesanan_fkey FOREIGN KEY (id_pesanan) REFERENCES public.pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: detail_pesanan detail_pesanan_id_varian_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT detail_pesanan_id_varian_fkey FOREIGN KEY (id_varian) REFERENCES public.varian_decant(id_varian) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: marketplace_resmi marketplace_resmi_m_id_sumber_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.marketplace_resmi
    ADD CONSTRAINT marketplace_resmi_m_id_sumber_fkey FOREIGN KEY (m_id_sumber) REFERENCES public.sumber_pengadaan(id_sumber) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: pembayaran pembayaran_id_pesanan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembayaran
    ADD CONSTRAINT pembayaran_id_pesanan_fkey FOREIGN KEY (id_pesanan) REFERENCES public.pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: pengiriman pengiriman_id_pesanan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengiriman
    ADD CONSTRAINT pengiriman_id_pesanan_fkey FOREIGN KEY (id_pesanan) REFERENCES public.pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: pesanan pesanan_id_pelanggan_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_id_pelanggan_fkey FOREIGN KEY (id_pelanggan) REFERENCES public.pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: pesanan pesanan_id_staff_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_id_staff_fkey FOREIGN KEY (id_staff) REFERENCES public.staff(id_staff) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: pesanan pesanan_id_toko_online_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_id_toko_online_fkey FOREIGN KEY (id_toko_online) REFERENCES public.toko_online(id_toko_online) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: produk_utuh produk_utuh_id_staff_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk_utuh
    ADD CONSTRAINT produk_utuh_id_staff_fkey FOREIGN KEY (id_staff) REFERENCES public.staff(id_staff) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: produk_utuh produk_utuh_id_sumber_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.produk_utuh
    ADD CONSTRAINT produk_utuh_id_sumber_fkey FOREIGN KEY (id_sumber) REFERENCES public.sumber_pengadaan(id_sumber) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: secondhand secondhand_s_id_sumber_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.secondhand
    ADD CONSTRAINT secondhand_s_id_sumber_fkey FOREIGN KEY (s_id_sumber) REFERENCES public.sumber_pengadaan(id_sumber) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: staff staff_id_manager_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff
    ADD CONSTRAINT staff_id_manager_fkey FOREIGN KEY (id_manager) REFERENCES public.staff(id_staff) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: toko_online toko_online_id_pemilik_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_online
    ADD CONSTRAINT toko_online_id_pemilik_fkey FOREIGN KEY (id_pemilik) REFERENCES public.pemilik_usaha(id_pemilik) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: toko_online toko_online_id_staff_marketing_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_online
    ADD CONSTRAINT toko_online_id_staff_marketing_fkey FOREIGN KEY (id_staff_marketing) REFERENCES public.staff(id_staff) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: toko_shopee toko_shopee_s_id_toko_online_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_shopee
    ADD CONSTRAINT toko_shopee_s_id_toko_online_fkey FOREIGN KEY (s_id_toko_online) REFERENCES public.toko_online(id_toko_online) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: toko_tokopedia toko_tokopedia_t_id_toko_online_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toko_tokopedia
    ADD CONSTRAINT toko_tokopedia_t_id_toko_online_fkey FOREIGN KEY (t_id_toko_online) REFERENCES public.toko_online(id_toko_online) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: varian_decant varian_decant_id_produk_utuh_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.varian_decant
    ADD CONSTRAINT varian_decant_id_produk_utuh_fkey FOREIGN KEY (id_produk_utuh) REFERENCES public.produk_utuh(id_produk_utuh) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict YlWoKsxh8LHDMpeOB9acoYbYzzQWde2hkQfcbTEgXLrBfMwXtSfiak97it8kP7I

