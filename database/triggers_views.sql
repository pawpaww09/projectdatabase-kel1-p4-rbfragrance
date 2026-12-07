CREATE OR REPLACE FUNCTION fn_cek_verifikasi_varian()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_cek_verifikasi_varian ON varian_decant;
CREATE TRIGGER trg_cek_verifikasi_varian
BEFORE INSERT OR UPDATE OF id_produk_utuh ON varian_decant
FOR EACH ROW
EXECUTE FUNCTION fn_cek_verifikasi_varian();

CREATE OR REPLACE FUNCTION fn_cek_downgrade_verifikasi()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_cek_downgrade_verifikasi ON produk_utuh;
CREATE TRIGGER trg_cek_downgrade_verifikasi
BEFORE UPDATE OF status_verifikasi ON produk_utuh
FOR EACH ROW
EXECUTE FUNCTION fn_cek_downgrade_verifikasi();

CREATE OR REPLACE FUNCTION fn_volume_ledger_detail_pesanan()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_volume_ledger_detail_pesanan ON detail_pesanan;
CREATE TRIGGER trg_volume_ledger_detail_pesanan
BEFORE INSERT OR UPDATE OR DELETE ON detail_pesanan
FOR EACH ROW
EXECUTE FUNCTION fn_volume_ledger_detail_pesanan();

CREATE OR REPLACE FUNCTION fn_kembalikan_stok_pesanan_batal()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_kembalikan_stok_pesanan_batal ON pesanan;
CREATE TRIGGER trg_kembalikan_stok_pesanan_batal
AFTER UPDATE OF status_pesanan ON pesanan
FOR EACH ROW
EXECUTE FUNCTION fn_kembalikan_stok_pesanan_batal();

CREATE OR REPLACE FUNCTION fn_validasi_status_pesanan()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_validasi_status_pesanan ON pesanan;
CREATE TRIGGER trg_validasi_status_pesanan
BEFORE INSERT OR UPDATE OF status_pesanan ON pesanan
FOR EACH ROW
EXECUTE FUNCTION fn_validasi_status_pesanan();

CREATE OR REPLACE FUNCTION fn_validasi_hierarki_staff()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_validasi_hierarki_staff ON staff;
CREATE TRIGGER trg_validasi_hierarki_staff
BEFORE INSERT OR UPDATE OF jabatan, id_manager ON staff
FOR EACH ROW
EXECUTE FUNCTION fn_validasi_hierarki_staff();

CREATE OR REPLACE FUNCTION fn_validasi_toko_shopee()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_validasi_toko_shopee ON toko_shopee;
CREATE TRIGGER trg_validasi_toko_shopee
BEFORE INSERT OR UPDATE OF s_id_toko_online ON toko_shopee
FOR EACH ROW
EXECUTE FUNCTION fn_validasi_toko_shopee();

CREATE OR REPLACE FUNCTION fn_validasi_toko_tokopedia()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_validasi_toko_tokopedia ON toko_tokopedia;
CREATE TRIGGER trg_validasi_toko_tokopedia
BEFORE INSERT OR UPDATE OF t_id_toko_online ON toko_tokopedia
FOR EACH ROW
EXECUTE FUNCTION fn_validasi_toko_tokopedia();

CREATE OR REPLACE FUNCTION fn_validasi_marketplace_resmi()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_validasi_marketplace_resmi ON marketplace_resmi;
CREATE TRIGGER trg_validasi_marketplace_resmi
BEFORE INSERT OR UPDATE OF m_id_sumber ON marketplace_resmi
FOR EACH ROW
EXECUTE FUNCTION fn_validasi_marketplace_resmi();

CREATE OR REPLACE FUNCTION fn_validasi_secondhand()
RETURNS TRIGGER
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

DROP TRIGGER IF EXISTS trg_validasi_secondhand ON secondhand;
CREATE TRIGGER trg_validasi_secondhand
BEFORE INSERT OR UPDATE OF s_id_sumber ON secondhand
FOR EACH ROW
EXECUTE FUNCTION fn_validasi_secondhand();

CREATE OR REPLACE VIEW v_stok_kritis AS
SELECT
    pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    pu.volume_asli_ml,
    pu.sisa_volume_ml,
    ROUND((pu.sisa_volume_ml::NUMERIC / pu.volume_asli_ml::NUMERIC) * 100, 2) AS persentase_sisa,
    CASE
        WHEN pu.sisa_volume_ml < 15 THEN 'Kritis'
        WHEN pu.sisa_volume_ml < 30 THEN 'Menipis'
        ELSE 'Aman'
    END AS status_alert,
    pu.status_verifikasi,
    pu.harga_beli,
    pu.tanggal_beli,
    sp.id_sumber,
    sp.nama_sumber,
    sp.jenis_pengadaan,
    COALESCE(mr.keterangan_verifikasi, sh.keterangan_verifikasi) AS keterangan_verifikasi,
    COALESCE(mr.kondisi_awal, sh.kondisi_awal)                   AS kondisi_awal,
    st.nama_staff                                                AS nama_staff_pengadaan
FROM produk_utuh pu
JOIN sumber_pengadaan sp       ON sp.id_sumber = pu.id_sumber
LEFT JOIN marketplace_resmi mr ON mr.m_id_sumber = sp.id_sumber
LEFT JOIN secondhand sh        ON sh.s_id_sumber = sp.id_sumber
JOIN staff st                  ON st.id_staff = pu.id_staff
ORDER BY
    CASE
        WHEN pu.sisa_volume_ml < 15 THEN 1
        WHEN pu.sisa_volume_ml < 30 THEN 2
        ELSE 3
    END,
    pu.sisa_volume_ml ASC,
    pu.id_produk_utuh ASC;

CREATE OR REPLACE VIEW v_top_movers_mingguan AS
WITH agg AS (
    SELECT
        pu.nama_parfum,
        pu.merk,
        vd.ukuran_ml,
        COALESCE(SUM(dp.jumlah_pesanan) FILTER (
            WHERE p.tanggal_pesanan >= NOW() - INTERVAL '7 days'
        ), 0)::INT AS unit_7_hari_terakhir,
        COALESCE(SUM(dp.jumlah_pesanan * vd.ukuran_ml) FILTER (
            WHERE p.tanggal_pesanan >= NOW() - INTERVAL '7 days'
        ), 0)::INT AS total_ml_7_hari_terakhir,
        COALESCE(SUM(dp.subtotal_harga) FILTER (
            WHERE p.tanggal_pesanan >= NOW() - INTERVAL '7 days'
        ), 0)::NUMERIC(12, 0) AS omzet_7_hari_terakhir,
        COALESCE(SUM(dp.jumlah_pesanan) FILTER (
            WHERE p.tanggal_pesanan >= NOW() - INTERVAL '14 days'
              AND p.tanggal_pesanan <  NOW() - INTERVAL '7 days'
        ), 0)::INT AS unit_7_hari_sebelumnya,
        COALESCE(SUM(dp.jumlah_pesanan * vd.ukuran_ml) FILTER (
            WHERE p.tanggal_pesanan >= NOW() - INTERVAL '14 days'
              AND p.tanggal_pesanan <  NOW() - INTERVAL '7 days'
        ), 0)::INT AS total_ml_7_hari_sebelumnya,
        COALESCE(SUM(dp.subtotal_harga) FILTER (
            WHERE p.tanggal_pesanan >= NOW() - INTERVAL '14 days'
              AND p.tanggal_pesanan <  NOW() - INTERVAL '7 days'
        ), 0)::NUMERIC(12, 0) AS omzet_7_hari_sebelumnya
    FROM detail_pesanan dp
    JOIN pesanan p         ON p.id_pesanan = dp.id_pesanan
    JOIN varian_decant vd  ON vd.id_varian = dp.id_varian
    JOIN produk_utuh pu    ON pu.id_produk_utuh = vd.id_produk_utuh
    WHERE p.status_pesanan <> 'Dibatalkan'
      AND p.tanggal_pesanan >= NOW() - INTERVAL '14 days'
    GROUP BY pu.nama_parfum, pu.merk, vd.ukuran_ml
)
SELECT
    nama_parfum,
    merk,
    ukuran_ml,
    unit_7_hari_terakhir,
    total_ml_7_hari_terakhir,
    omzet_7_hari_terakhir,
    unit_7_hari_sebelumnya,
    total_ml_7_hari_sebelumnya,
    omzet_7_hari_sebelumnya,
    (unit_7_hari_terakhir - unit_7_hari_sebelumnya)     AS selisih_unit,
    (omzet_7_hari_terakhir - omzet_7_hari_sebelumnya)   AS selisih_omzet,
    CASE
        WHEN omzet_7_hari_sebelumnya > 0 THEN
            ROUND(((omzet_7_hari_terakhir - omzet_7_hari_sebelumnya)::NUMERIC / omzet_7_hari_sebelumnya) * 100, 2)
        WHEN omzet_7_hari_terakhir > 0 THEN 100.00
        ELSE 0.00
    END AS pertumbuhan_omzet_persen,
    (unit_7_hari_terakhir + unit_7_hari_sebelumnya)         AS total_unit_14_hari,
    (total_ml_7_hari_terakhir + total_ml_7_hari_sebelumnya) AS total_ml_14_hari,
    (omzet_7_hari_terakhir + omzet_7_hari_sebelumnya)       AS total_omzet_14_hari
FROM agg
ORDER BY omzet_7_hari_terakhir DESC, unit_7_hari_terakhir DESC, nama_parfum ASC;

CREATE OR REPLACE VIEW v_profit_per_botol AS
WITH omzet_produk AS (
    SELECT
        vd.id_produk_utuh,
        COUNT(DISTINCT p.id_pesanan)::INT                       AS jumlah_transaksi,
        COALESCE(SUM(dp.jumlah_pesanan), 0)::INT                AS total_unit_terjual,
        COALESCE(SUM(dp.jumlah_pesanan * vd.ukuran_ml), 0)::INT AS volume_terjual_ml,
        COALESCE(SUM(dp.subtotal_harga), 0)::NUMERIC(12, 0)     AS total_omzet
    FROM varian_decant vd
    JOIN detail_pesanan dp ON dp.id_varian = vd.id_varian
    JOIN pesanan p         ON p.id_pesanan = dp.id_pesanan
    WHERE p.status_pesanan <> 'Dibatalkan'
    GROUP BY vd.id_produk_utuh
)
SELECT
    pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    pu.tanggal_beli,
    pu.status_verifikasi,
    sp.nama_sumber,
    sp.jenis_pengadaan,
    pu.volume_asli_ml,
    pu.sisa_volume_ml,
    COALESCE(op.volume_terjual_ml, 0)  AS volume_terjual_ml,
    COALESCE(op.total_unit_terjual, 0) AS total_unit_terjual,
    COALESCE(op.jumlah_transaksi, 0)   AS jumlah_transaksi,
    pu.harga_beli,
    COALESCE(op.total_omzet, 0)::NUMERIC(12, 0)                  AS total_omzet,
    (COALESCE(op.total_omzet, 0) - pu.harga_beli)::NUMERIC(12, 0) AS estimasi_profit_rugi,
    ROUND((COALESCE(op.total_omzet, 0)::NUMERIC / pu.harga_beli) * 100, 2) AS persen_balik_modal,
    CASE
        WHEN COALESCE(op.total_omzet, 0) >= pu.harga_beli THEN 'Balik Modal (Profit)'
        ELSE 'Belum Balik Modal'
    END AS status_balik_modal
FROM produk_utuh pu
JOIN sumber_pengadaan sp  ON sp.id_sumber = pu.id_sumber
LEFT JOIN omzet_produk op ON op.id_produk_utuh = pu.id_produk_utuh
ORDER BY persen_balik_modal DESC, estimasi_profit_rugi DESC;

CREATE OR REPLACE VIEW v_dead_stock AS
WITH penjualan_terakhir AS (
    SELECT
        vd.id_produk_utuh,
        MAX(p.tanggal_pesanan) AS terakhir_terjual
    FROM varian_decant vd
    JOIN detail_pesanan dp ON dp.id_varian = vd.id_varian
    JOIN pesanan p         ON p.id_pesanan = dp.id_pesanan
    WHERE p.status_pesanan <> 'Dibatalkan'
    GROUP BY vd.id_produk_utuh
)
SELECT
    pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    pu.volume_asli_ml,
    pu.sisa_volume_ml,
    ROUND((pu.sisa_volume_ml::NUMERIC / pu.volume_asli_ml::NUMERIC) * 100, 2) AS persentase_sisa,
    pu.harga_beli,
    pu.tanggal_beli,
    sp.nama_sumber,
    sp.jenis_pengadaan,
    pt.terakhir_terjual,
    CASE
        WHEN pt.terakhir_terjual IS NOT NULL THEN
            EXTRACT(DAY FROM (NOW() - pt.terakhir_terjual))::INT
        ELSE
            (CURRENT_DATE - pu.tanggal_beli)::INT
    END AS hari_tanpa_penjualan
FROM produk_utuh pu
JOIN sumber_pengadaan sp        ON sp.id_sumber = pu.id_sumber
LEFT JOIN penjualan_terakhir pt ON pt.id_produk_utuh = pu.id_produk_utuh
WHERE pu.status_verifikasi = 'Terverifikasi'
  AND pu.sisa_volume_ml > 0
  AND (
      pt.terakhir_terjual IS NULL
      OR pt.terakhir_terjual < NOW() - INTERVAL '14 days'
  )
ORDER BY hari_tanpa_penjualan DESC, pu.sisa_volume_ml DESC;

CREATE OR REPLACE VIEW v_antrean_racik AS
SELECT
    pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    vd.id_varian,
    vd.ukuran_ml,
    pu.sisa_volume_ml,
    COUNT(DISTINCT p.id_pesanan)::INT                         AS jumlah_pesanan_diproses,
    SUM(dp.jumlah_pesanan)::INT                               AS total_botol_decant,
    SUM(dp.jumlah_pesanan * vd.ukuran_ml)::INT                AS total_ml_diracik,
    STRING_AGG(DISTINCT '#' || p.id_pesanan::TEXT, ', '
               ORDER BY '#' || p.id_pesanan::TEXT)            AS daftar_id_pesanan,
    MIN(p.tanggal_pesanan)                                    AS pesanan_tertua
FROM pesanan p
JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
JOIN varian_decant vd  ON vd.id_varian = dp.id_varian
JOIN produk_utuh pu    ON pu.id_produk_utuh = vd.id_produk_utuh
WHERE p.status_pesanan = 'Diproses'
GROUP BY
    pu.id_produk_utuh,
    pu.nama_parfum,
    pu.merk,
    vd.id_varian,
    vd.ukuran_ml,
    pu.sisa_volume_ml
ORDER BY total_ml_diracik DESC, pu.nama_parfum ASC, vd.ukuran_ml ASC;

CREATE OR REPLACE VIEW v_profil_pelanggan AS
WITH ringkasan_pesanan AS (
    SELECT
        p.id_pesanan,
        p.id_pelanggan,
        p.tanggal_pesanan,
        p.status_pesanan,
        t.nama_toko,
        t.platform,
        pb.metode_pembayaran,
        COALESCE(SUM(dp.subtotal_harga), 0)::NUMERIC(12, 0) AS nilai_pesanan
    FROM pesanan p
    JOIN toko_online t          ON t.id_toko_online = p.id_toko_online
    LEFT JOIN pembayaran pb     ON pb.id_pesanan = p.id_pesanan
    LEFT JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
    GROUP BY
        p.id_pesanan, p.id_pelanggan, p.tanggal_pesanan,
        p.status_pesanan, t.nama_toko, t.platform, pb.metode_pembayaran
),
agregasi AS (
    SELECT
        pl.id_pelanggan,
        pl.nama_pelanggan,
        pl.nomor_hp,
        pl.alamat,
        pl.email,
        COUNT(rp.id_pesanan)::INT AS total_semua_order,
        COUNT(rp.id_pesanan) FILTER (
            WHERE rp.status_pesanan = 'Selesai'
        )::INT AS total_order_selesai,
        COUNT(rp.id_pesanan) FILTER (
            WHERE rp.status_pesanan IN ('Menunggu Konfirmasi', 'Diproses', 'Dikirim')
        )::INT AS total_order_aktif,
        COALESCE(SUM(rp.nilai_pesanan) FILTER (
            WHERE rp.status_pesanan = 'Selesai'
        ), 0)::NUMERIC(12, 0) AS total_belanja_selesai,
        COALESCE(SUM(rp.nilai_pesanan) FILTER (
            WHERE rp.status_pesanan <> 'Dibatalkan'
        ), 0)::NUMERIC(12, 0) AS total_belanja_valid,
        STRING_AGG(DISTINCT rp.nama_toko || ' (' || rp.platform || ')', ', '
                   ORDER BY rp.nama_toko || ' (' || rp.platform || ')') AS daftar_toko,
        COUNT(DISTINCT rp.platform)::INT AS jumlah_platform,
        COUNT(rp.id_pesanan) FILTER (
            WHERE rp.status_pesanan = 'Dibatalkan'
              AND rp.metode_pembayaran = 'COD'
        )::INT AS jumlah_batal_cod,
        MAX(rp.tanggal_pesanan) AS transaksi_terakhir
    FROM pelanggan pl
    LEFT JOIN ringkasan_pesanan rp ON rp.id_pelanggan = pl.id_pelanggan
    GROUP BY
        pl.id_pelanggan, pl.nama_pelanggan, pl.nomor_hp, pl.alamat, pl.email
)
SELECT
    id_pelanggan,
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
        WHEN total_order_selesai >= 2 THEN 'Repeat Buyer'
        WHEN total_order_selesai = 1  THEN 'Pelanggan Baru'
        ELSE 'Belum Selesai'
    END AS status_pelanggan,
    jumlah_batal_cod,
    CASE
        WHEN jumlah_batal_cod >= 2 THEN 'Risiko Tinggi COD'
        WHEN jumlah_batal_cod = 1  THEN 'Perlu Pengawasan COD'
        ELSE 'Aman'
    END AS indikator_risiko_cod,
    transaksi_terakhir
FROM agregasi
ORDER BY total_order_selesai DESC, total_belanja_selesai DESC, id_pelanggan ASC;
