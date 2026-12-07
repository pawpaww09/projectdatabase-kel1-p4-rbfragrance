<?php
require_once __DIR__ . '/../includes/layout.php';
requireRole([ROLE_PEMILIK, ROLE_MANAJER, ROLE_SUPPLIER, ROLE_MARKETING]);

$canEdit = canEditSupply();
$staffId = currentStaffId();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    requireValidCsrf('pages/supply.php');
    if (!$canEdit) {
        setFlash('error', 'Peran ' . currentRole() . ' hanya memiliki akses baca (read-only) pada modul Supply & Stok.');
        redirectTo('pages/supply.php');
    }

    $action = (string) ($_POST['action'] ?? '');

    if ($action === 'add_produk') {
        $nama   = trim((string) ($_POST['nama_parfum'] ?? ''));
        $merk   = trim((string) ($_POST['merk'] ?? ''));
        $vol    = (int) ($_POST['volume_asli_ml'] ?? 0);
        $harga  = (int) ($_POST['harga_beli'] ?? 0);
        $tgl    = (string) ($_POST['tanggal_beli'] ?? date('Y-m-d'));
        $sumber = (int) ($_POST['id_sumber'] ?? 0);
        $picId  = $staffId ?? (int) ($_POST['id_staff'] ?? 0);

        $res = @pg_query_params($conn, "
            INSERT INTO produk_utuh
                (nama_parfum, merk, volume_asli_ml, sisa_volume_ml, harga_beli, tanggal_beli, status_verifikasi, id_staff, id_sumber)
            VALUES ($1, $2, $3, $4, $5, $6, 'Belum Terverifikasi', $7, $8)
        ", array($nama, $merk, $vol, $vol, $harga, $tgl, $picId, $sumber));

        if ($res) {
            setFlash('success', "Produk utuh \"$nama\" berhasil ditambahkan.");
        } else {
            setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
        }
    } elseif ($action === 'verify_produk') {
        $id  = (int) ($_POST['id_produk_utuh'] ?? 0);
        $res = @pg_query_params($conn, "UPDATE produk_utuh SET status_verifikasi = 'Terverifikasi' WHERE id_produk_utuh = $1", array($id));
        if ($res) setFlash('success', "Produk #$id berhasil diverifikasi.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'add_varian') {
        $idProduk = (int) ($_POST['id_produk_utuh'] ?? 0);
        $ukuran   = (int) ($_POST['ukuran_ml'] ?? 0);
        $harga    = (int) ($_POST['harga_jual'] ?? 0);

        $res = @pg_query_params($conn, "
            INSERT INTO varian_decant (id_produk_utuh, ukuran_ml, harga_jual)
            VALUES ($1, $2, $3)
        ", array($idProduk, $ukuran, $harga));

        if ($res) setFlash('success', "Varian decant {$ukuran} ml berhasil ditambahkan.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'edit_varian') {
        $id    = (int) ($_POST['id_varian'] ?? 0);
        $harga = (int) ($_POST['harga_jual'] ?? 0);
        $res   = @pg_query_params($conn, "UPDATE varian_decant SET harga_jual = $1 WHERE id_varian = $2", array($harga, $id));
        if ($res) setFlash('success', "Harga jual varian #$id berhasil diperbarui.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'delete_produk') {
        $id  = (int) ($_POST['id_produk_utuh'] ?? 0);
        $res = @pg_query_params($conn, "DELETE FROM produk_utuh WHERE id_produk_utuh = $1", array($id));
        if ($res) setFlash('success', "Produk utuh #$id berhasil dihapus.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'delete_varian') {
        $id  = (int) ($_POST['id_varian'] ?? 0);
        $res = @pg_query_params($conn, "DELETE FROM varian_decant WHERE id_varian = $1", array($id));
        if ($res) setFlash('success', "Varian decant #$id berhasil dihapus.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'add_sumber') {
        $nama    = trim((string) ($_POST['nama_sumber'] ?? ''));
        $jenis   = (string) ($_POST['jenis_pengadaan'] ?? '');
        $ket     = trim((string) ($_POST['keterangan_verifikasi'] ?? ''));
        $kondisi = trim((string) ($_POST['kondisi_awal'] ?? ''));

        pg_query($conn, "BEGIN");
        $res = @pg_query_params($conn, "
            INSERT INTO sumber_pengadaan (nama_sumber, jenis_pengadaan)
            VALUES ($1, $2) RETURNING id_sumber
        ", array($nama, $jenis));

        $ok = false;
        if ($res) {
            $newId = (int) (pg_fetch_assoc($res)['id_sumber'] ?? 0);
            if ($jenis === 'Marketplace Resmi') {
                $sub = @pg_query_params($conn, "
                    INSERT INTO marketplace_resmi (m_id_sumber, keterangan_verifikasi, kondisi_awal)
                    VALUES ($1, $2, $3)
                ", array($newId, $ket, $kondisi !== '' ? $kondisi : null));
            } else {
                $sub = @pg_query_params($conn, "
                    INSERT INTO secondhand (s_id_sumber, keterangan_verifikasi, kondisi_awal)
                    VALUES ($1, $2, $3)
                ", array($newId, $ket, $kondisi !== '' ? $kondisi : null));
            }
            $ok = (bool) $sub;
        }

        if ($ok) {
            pg_query($conn, "COMMIT");
            setFlash('success', "Sumber pengadaan \"$nama\" berhasil disimpan.");
        } else {
            $err = parsePgErrorMsg(pg_last_error($conn));
            pg_query($conn, "ROLLBACK");
            setFlash('error', $err);
        }
    }

    redirectTo('pages/supply.php');
}

$produkList = pg_fetch_all(pg_query($conn, "SELECT * FROM v_stok_kritis")) ?: [];
$varianList = pg_fetch_all(pg_query($conn, "
    SELECT vd.id_varian, vd.ukuran_ml, vd.harga_jual,
           pu.id_produk_utuh, pu.nama_parfum, pu.merk, pu.sisa_volume_ml
    FROM varian_decant vd
    JOIN produk_utuh pu ON pu.id_produk_utuh = vd.id_produk_utuh
    ORDER BY pu.nama_parfum ASC, vd.ukuran_ml ASC
")) ?: [];

$sumberList = pg_fetch_all(pg_query($conn, "
    SELECT sp.id_sumber, sp.nama_sumber, sp.jenis_pengadaan,
           COALESCE(mr.keterangan_verifikasi, sh.keterangan_verifikasi) AS keterangan_verifikasi,
           COALESCE(mr.kondisi_awal, sh.kondisi_awal) AS kondisi_awal
    FROM sumber_pengadaan sp
    LEFT JOIN marketplace_resmi mr ON mr.m_id_sumber = sp.id_sumber
    LEFT JOIN secondhand sh ON sh.s_id_sumber = sp.id_sumber
    ORDER BY sp.id_sumber DESC
")) ?: [];

$staffList = pg_fetch_all(pg_query($conn, "SELECT id_staff, nama_staff, jabatan FROM staff ORDER BY nama_staff")) ?: [];

renderLayoutHeader('Supply & Stok', 'supply');
?>

<div class="page-header">
  <div>
    <h1 class="page-title">Supply &amp; Stok Parfum</h1>
    <p class="page-subtitle">Kelola botol parfum utuh, verifikasi, varian decant (2/5/10 ml), dan sumber pengadaan.</p>
  </div>

  <?php if ($canEdit): ?>
    <div class="header-actions">
      <button type="button" class="btn btn-white" data-modal-open="modalVarian">+ Varian Decant</button>
      <button type="button" class="btn btn-dark" data-modal-open="modalProduk">+ Produk Utuh</button>
    </div>
  <?php else: ?>
    <span class="pill pill-info">Mode Baca (<?= e(currentRole()) ?>)</span>
  <?php endif; ?>
</div>

<div data-tab-group>
  <div class="tabs-bar">
    <button type="button" class="tab-btn active" data-tab-target="tab-produk">Produk Utuh (<?= count($produkList) ?>)</button>
    <button type="button" class="tab-btn" data-tab-target="tab-varian">Varian Decant (<?= count($varianList) ?>)</button>
    <button type="button" class="tab-btn" data-tab-target="tab-sumber">Sumber Pengadaan (<?= count($sumberList) ?>)</button>
  </div>

  <div id="tab-produk" class="tab-panel active">
    <div class="card" id="stok-kritis">
      <div class="card-head">
        <h3 class="card-title">Daftar Produk Utuh</h3>
        <input type="search" class="form-control" style="max-width: 260px;"
               placeholder="Cari parfum / merk..." oninput="filterTableRows(this, '#tblProduk')">
      </div>
      <div class="table-wrap">
        <table class="data-table" id="tblProduk">
          <thead>
            <tr>
              <th>Parfum</th>
              <th>Sumber</th>
              <th>Sisa Volume</th>
              <th>Status Stok</th>
              <th>Verifikasi</th>
              <?php if ($canEdit): ?><th>Aksi</th><?php endif; ?>
            </tr>
          </thead>
          <tbody>
            <?php foreach ($produkList as $p):
              $alertClass = $p['status_alert'] === 'Kritis' ? 'pill-danger' : ($p['status_alert'] === 'Menipis' ? 'pill-warn' : 'pill-success');
              $verifClass = $p['status_verifikasi'] === 'Terverifikasi' ? 'pill-lime' : 'pill-muted';
            ?>
              <tr>
                <td>
                  <div class="fw-700"><?= e($p['nama_parfum']) ?></div>
                  <div class="text-muted" style="font-size: 12px;"><?= e($p['merk']) ?></div>
                </td>
                <td><?= e($p['nama_sumber']) ?></td>
                <td class="fw-700"><?= (int) $p['sisa_volume_ml'] ?> / <?= (int) $p['volume_asli_ml'] ?> ml</td>
                <td><span class="pill <?= $alertClass ?>"><?= e($p['status_alert']) ?></span></td>
                <td><span class="pill <?= $verifClass ?>"><?= e($p['status_verifikasi']) ?></span></td>
                <?php if ($canEdit): ?>
                  <td>
                    <div class="flex-gap">
                      <?php if ($p['status_verifikasi'] !== 'Terverifikasi'): ?>
                        <form method="post" style="display:inline;">
                          <?= csrfField() ?>
                          <input type="hidden" name="action" value="verify_produk">
                          <input type="hidden" name="id_produk_utuh" value="<?= (int) $p['id_produk_utuh'] ?>">
                          <button type="submit" class="btn btn-lime btn-sm">Verifikasi</button>
                        </form>
                      <?php else: ?>
                        <span class="pill pill-muted">Siap jual</span>
                      <?php endif; ?>
                      <form method="post" style="display:inline;" onsubmit="return confirm('Hapus produk <?= e($p['nama_parfum']) ?>?');">
                        <?= csrfField() ?>
                        <input type="hidden" name="action" value="delete_produk">
                        <input type="hidden" name="id_produk_utuh" value="<?= (int) $p['id_produk_utuh'] ?>">
                        <button type="submit" class="btn btn-danger btn-sm">Hapus</button>
                      </form>
                    </div>
                  </td>
                <?php endif; ?>
              </tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
    </div>
  </div>

  <div id="tab-varian" class="tab-panel">
    <div class="card">
      <div class="card-head">
        <h3 class="card-title">Daftar Varian Decant</h3>
        <input type="search" class="form-control" style="max-width: 260px;"
               placeholder="Cari varian..." oninput="filterTableRows(this, '#tblVarian')">
      </div>
      <div class="table-wrap">
        <table class="data-table" id="tblVarian">
          <thead>
            <tr>
              <th>Parfum</th>
              <th>Ukuran</th>
              <th>Harga Jual</th>
              <th>Sisa Botol</th>
              <?php if ($canEdit): ?><th>Aksi</th><?php endif; ?>
            </tr>
          </thead>
          <tbody>
            <?php foreach ($varianList as $v): ?>
              <tr>
                <td class="fw-700"><?= e($v['nama_parfum']) ?> <span class="text-muted">(<?= e($v['merk']) ?>)</span></td>
                <td><span class="pill pill-dark"><?= (int) $v['ukuran_ml'] ?> ml</span></td>
                <td class="fw-700"><?= e(formatRupiah($v['harga_jual'])) ?></td>
                <td><?= (int) $v['sisa_volume_ml'] ?> ml</td>
                <?php if ($canEdit): ?>
                  <td>
                    <div class="flex-gap">
                      <button type="button" class="btn btn-white btn-sm"
                              onclick='openEditVarian(<?= json_encode([
                                  "id" => (int) $v["id_varian"],
                                  "label" => $v["nama_parfum"] . " (" . (int) $v["ukuran_ml"] . " ml)",
                                  "harga" => (int) $v["harga_jual"],
                              ], JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT) ?>)'>
                        Edit
                      </button>
                      <form method="post" style="display:inline;" onsubmit="return confirm('Hapus varian <?= e($v['nama_parfum']) ?> <?= (int) $v['ukuran_ml'] ?> ml?');">
                        <?= csrfField() ?>
                        <input type="hidden" name="action" value="delete_varian">
                        <input type="hidden" name="id_varian" value="<?= (int) $v['id_varian'] ?>">
                        <button type="submit" class="btn btn-danger btn-sm">Hapus</button>
                      </form>
                    </div>
                  </td>
                <?php endif; ?>
              </tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
    </div>
  </div>

  <div id="tab-sumber" class="tab-panel">
    <div class="card">
      <div class="card-head">
        <h3 class="card-title">Sumber Pengadaan</h3>
        <?php if ($canEdit): ?>
          <button type="button" class="btn btn-dark btn-sm" data-modal-open="modalSumber">+ Sumber</button>
        <?php endif; ?>
      </div>
      <div class="table-wrap">
        <table class="data-table">
          <thead><tr><th>Nama Sumber</th><th>Jenis</th><th>Keterangan</th><th>Kondisi Awal</th></tr></thead>
          <tbody>
            <?php foreach ($sumberList as $s): ?>
              <tr>
                <td class="fw-700"><?= e($s['nama_sumber']) ?></td>
                <td><span class="pill <?= $s['jenis_pengadaan'] === 'Marketplace Resmi' ? 'pill-info' : 'pill-warn' ?>"><?= e($s['jenis_pengadaan']) ?></span></td>
                <td><?= e($s['keterangan_verifikasi']) ?></td>
                <td><?= e($s['kondisi_awal'] ?: '-') ?></td>
              </tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</div>

<?php if ($canEdit): ?>
<div class="modal-backdrop" id="modalProduk">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Tambah Produk Utuh</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="add_produk">
      <div class="form-grid">
        <div class="form-group"><label class="form-label">Nama Parfum</label><input class="form-control" name="nama_parfum" required></div>
        <div class="form-group"><label class="form-label">Merk</label><input class="form-control" name="merk" required></div>
        <div class="form-group"><label class="form-label">Volume Asli (ml)</label><input class="form-control" type="number" min="1" name="volume_asli_ml" required value="100"></div>
        <div class="form-group"><label class="form-label">Harga Beli (Rp)</label><input class="form-control" type="number" min="1" name="harga_beli" required></div>
        <div class="form-group"><label class="form-label">Tanggal Beli</label><input class="form-control" type="date" name="tanggal_beli" required value="<?= date('Y-m-d') ?>"></div>
        <div class="form-group">
          <label class="form-label">Sumber Pengadaan</label>
          <select class="form-control" name="id_sumber" required>
            <?php foreach ($sumberList as $s): ?>
              <option value="<?= (int) $s['id_sumber'] ?>"><?= e($s['nama_sumber']) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
        <?php if ($staffId === null): ?>
          <div class="form-group full">
            <label class="form-label">Staf Penanggung Jawab</label>
            <select class="form-control" name="id_staff" required>
              <?php foreach ($staffList as $st): ?>
                <option value="<?= (int) $st['id_staff'] ?>"><?= e($st['nama_staff']) ?> (<?= e($st['jabatan']) ?>)</option>
              <?php endforeach; ?>
            </select>
          </div>
        <?php endif; ?>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Simpan</button></div>
    </form>
  </div>
</div>

<div class="modal-backdrop" id="modalVarian">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Buat Varian Decant</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="add_varian">
      <div class="form-grid">
        <div class="form-group full">
          <label class="form-label">Produk Utuh</label>
          <select class="form-control" name="id_produk_utuh" required>
            <?php foreach ($produkList as $p): ?>
              <option value="<?= (int) $p['id_produk_utuh'] ?>"><?= e($p['nama_parfum']) ?> (<?= e($p['status_verifikasi']) ?>)</option>
            <?php endforeach; ?>
          </select>
        </div>
        <div class="form-group">
          <label class="form-label">Ukuran</label>
          <select class="form-control" name="ukuran_ml" required>
            <option value="2">2 ml</option><option value="5">5 ml</option><option value="10">10 ml</option>
          </select>
        </div>
        <div class="form-group"><label class="form-label">Harga Jual (Rp)</label><input class="form-control" type="number" min="1" name="harga_jual" required></div>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-lime">Simpan Varian</button></div>
    </form>
  </div>
</div>

<div class="modal-backdrop" id="modalSumber">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Tambah Sumber Pengadaan</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="add_sumber">
      <div class="form-grid">
        <div class="form-group"><label class="form-label">Nama Sumber</label><input class="form-control" name="nama_sumber" required></div>
        <div class="form-group">
          <label class="form-label">Jenis</label>
          <select class="form-control" name="jenis_pengadaan" required>
            <option value="Marketplace Resmi">Marketplace Resmi</option>
            <option value="Second Hand">Second Hand</option>
          </select>
        </div>
        <div class="form-group full"><label class="form-label">Keterangan Verifikasi</label><input class="form-control" name="keterangan_verifikasi" required></div>
        <div class="form-group full"><label class="form-label">Kondisi Awal (Wajib untuk Second Hand)</label><input class="form-control" name="kondisi_awal"></div>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Simpan</button></div>
    </form>
  </div>
</div>

<div class="modal-backdrop" id="modalEditVarian">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Edit Harga Varian Decant</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="edit_varian">
      <input type="hidden" name="id_varian" id="edit_vr_id">
      <div class="form-group mb-12">
        <label class="form-label">Varian</label>
        <input class="form-control" id="edit_vr_label" readonly>
      </div>
      <div class="form-group mb-12">
        <label class="form-label">Harga Jual Baru (Rp)</label>
        <input class="form-control" type="number" min="1" name="harga_jual" id="edit_vr_harga" required>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Perbarui Harga</button></div>
    </form>
  </div>
</div>

<script>
function openEditVarian(data) {
  document.getElementById('edit_vr_id').value = data.id;
  document.getElementById('edit_vr_label').value = data.label;
  document.getElementById('edit_vr_harga').value = data.harga;
  document.getElementById('modalEditVarian').classList.add('open');
}
</script>
<?php endif; ?>

<?php renderLayoutFooter(); ?>
