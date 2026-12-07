<?php
require_once __DIR__ . '/../includes/layout.php';
requireRole([ROLE_PEMILIK, ROLE_MANAJER]);

$onlyOwner = isPemilik();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    requireValidCsrf('pages/staf_toko.php');
    $action = (string) ($_POST['action'] ?? '');

    if (in_array($action, ['add_staff', 'edit_staff', 'delete_staff', 'update_pemilik'], true) && !$onlyOwner) {
        setFlash('error', 'Sesuai Fase 1, hanya Pemilik Usaha yang dapat mengubah data Pemilik & Staf.');
        redirectTo('pages/staf_toko.php');
    }

    if ($action === 'add_staff') {
        $nama   = trim((string) ($_POST['nama_staff'] ?? ''));
        $hp     = trim((string) ($_POST['nomor_hp'] ?? ''));
        $alamat = trim((string) ($_POST['alamat'] ?? ''));
        $email  = trim((string) ($_POST['email'] ?? ''));
        $pass   = (string) ($_POST['password'] ?? '');
        $jab    = (string) ($_POST['jabatan'] ?? 'Marketing');
        $gaji   = (int) ($_POST['gaji'] ?? 0);
        $mgrRaw = (string) ($_POST['id_manager'] ?? '');
        $mgrId  = $mgrRaw !== '' ? (int) $mgrRaw : null;

        $res = @pg_query_params($conn, "
            INSERT INTO staff (nama_staff, nomor_hp, alamat, email, password_hash, jabatan, gaji, id_manager)
            VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
        ", array($nama, $hp, $alamat, $email, hashPassword($pass !== '' ? $pass : 'password'), $jab, $gaji, $mgrId));

        if ($res) setFlash('success', "Staf \"$nama\" ($jab) berhasil ditambahkan.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'edit_staff') {
        $id     = (int) ($_POST['id_staff'] ?? 0);
        $nama   = trim((string) ($_POST['nama_staff'] ?? ''));
        $hp     = trim((string) ($_POST['nomor_hp'] ?? ''));
        $alamat = trim((string) ($_POST['alamat'] ?? ''));
        $jab    = (string) ($_POST['jabatan'] ?? 'Marketing');
        $gaji   = (int) ($_POST['gaji'] ?? 0);
        $mgrRaw = (string) ($_POST['id_manager'] ?? '');
        $mgrId  = $mgrRaw !== '' ? (int) $mgrRaw : null;

        $res = @pg_query_params($conn, "
            UPDATE staff
               SET nama_staff = $1,
                   nomor_hp   = $2,
                   alamat     = $3,
                   jabatan    = $4,
                   gaji       = $5,
                   id_manager = $6
             WHERE id_staff   = $7
        ", array($nama, $hp, $alamat, $jab, $gaji, $mgrId, $id));

        if ($res) setFlash('success', "Data staf \"$nama\" berhasil diperbarui.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'delete_staff') {
        $id  = (int) ($_POST['id_staff'] ?? 0);
        $res = @pg_query_params($conn, "DELETE FROM staff WHERE id_staff = $1", array($id));
        if ($res) setFlash('success', "Staf #$id berhasil dihapus.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'add_toko') {
        $namaToko  = trim((string) ($_POST['nama_toko'] ?? ''));
        $platform  = (string) ($_POST['platform'] ?? 'Shopee');
        $deskripsi = trim((string) ($_POST['deskripsi_toko'] ?? ''));
        $urlToko   = trim((string) ($_POST['url_toko'] ?? ''));
        $idPemilik = (int) ($_POST['id_pemilik'] ?? 1);
        $idMkt     = (int) ($_POST['id_staff_marketing'] ?? 0);

        pg_query($conn, "BEGIN");
        $res = @pg_query_params($conn, "
            INSERT INTO toko_online (nama_toko, platform, deskripsi_toko, id_pemilik, id_staff_marketing)
            VALUES ($1, $2, $3, $4, $5) RETURNING id_toko_online
        ", array($namaToko, $platform, $deskripsi, $idPemilik, $idMkt));

        $ok = false;
        if ($res) {
            $newId = (int) (pg_fetch_assoc($res)['id_toko_online'] ?? 0);
            if ($platform === 'Shopee') {
                $sub = @pg_query_params($conn, "INSERT INTO toko_shopee (s_id_toko_online, url_toko) VALUES ($1, $2)", array($newId, $urlToko));
            } else {
                $sub = @pg_query_params($conn, "INSERT INTO toko_tokopedia (t_id_toko_online, url_toko) VALUES ($1, $2)", array($newId, $urlToko));
            }
            $ok = (bool) $sub;
        }

        if ($ok) {
            pg_query($conn, "COMMIT");
            setFlash('success', "Toko online \"$namaToko\" ($platform) berhasil ditambahkan.");
        } else {
            $err = parsePgErrorMsg(pg_last_error($conn));
            pg_query($conn, "ROLLBACK");
            setFlash('error', $err);
        }
    } elseif ($action === 'delete_toko') {
        $id  = (int) ($_POST['id_toko_online'] ?? 0);
        $res = @pg_query_params($conn, "DELETE FROM toko_online WHERE id_toko_online = $1", array($id));
        if ($res) setFlash('success', "Toko online #$id berhasil dihapus.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'update_pemilik') {
        $res = @pg_query_params($conn, "
            UPDATE pemilik_usaha
               SET nama_pemilik = $1,
                   nomor_hp     = $2,
                   alamat       = $3
             WHERE id_pemilik   = $4
        ", array(
            trim((string) ($_POST['nama_pemilik'] ?? '')),
            trim((string) ($_POST['nomor_hp'] ?? '')),
            trim((string) ($_POST['alamat'] ?? '')),
            (int) ($_POST['id_pemilik'] ?? 1),
        ));
        if ($res) setFlash('success', 'Profil Pemilik Usaha berhasil diperbarui.');
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    }

    redirectTo('pages/staf_toko.php');
}

$staffList = pg_fetch_all(pg_query($conn, "
    SELECT s.*,
           m.nama_staff AS nama_manajer,
           COALESCE(sup.jml_produk, 0)      AS jml_produk,
           COALESCE(sup.nilai_pengadaan, 0) AS nilai_pengadaan,
           COALESCE(mkt.jml_pesanan, 0)     AS jml_pesanan,
           COALESCE(mkt.nilai_penjualan, 0) AS nilai_penjualan
    FROM staff s
    LEFT JOIN staff m ON m.id_staff = s.id_manager
    LEFT JOIN (
        SELECT id_staff,
               COUNT(*)::INT AS jml_produk,
               COALESCE(SUM(harga_beli), 0)::NUMERIC(12,0) AS nilai_pengadaan
        FROM produk_utuh
        GROUP BY id_staff
    ) sup ON sup.id_staff = s.id_staff
    LEFT JOIN (
        SELECT p.id_staff,
               COUNT(DISTINCT p.id_pesanan)::INT AS jml_pesanan,
               COALESCE(SUM(dp.subtotal_harga), 0)::NUMERIC(12,0) AS nilai_penjualan
        FROM pesanan p
        LEFT JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
        WHERE p.status_pesanan <> 'Dibatalkan'
        GROUP BY p.id_staff
    ) mkt ON mkt.id_staff = s.id_staff
    ORDER BY
        CASE s.jabatan WHEN 'Manajer' THEN 1 WHEN 'Supplier' THEN 2 ELSE 3 END,
        s.nama_staff ASC
")) ?: [];

$managers       = array_values(array_filter($staffList, fn($s) => $s['jabatan'] === 'Manajer'));
$marketingStaff = array_values(array_filter($staffList, fn($s) => $s['jabatan'] === 'Marketing'));

$tokoList = pg_fetch_all(pg_query($conn, "
    SELECT t.*,
           COALESCE(ts.url_toko, tt.url_toko) AS url_toko,
           s.nama_staff AS nama_marketing,
           pm.nama_pemilik
    FROM toko_online t
    LEFT JOIN toko_shopee ts ON ts.s_id_toko_online = t.id_toko_online
    LEFT JOIN toko_tokopedia tt ON tt.t_id_toko_online = t.id_toko_online
    JOIN staff s ON s.id_staff = t.id_staff_marketing
    JOIN pemilik_usaha pm ON pm.id_pemilik = t.id_pemilik
    ORDER BY t.platform, t.nama_toko
")) ?: [];

$pemilik = pg_fetch_assoc(pg_query($conn, "SELECT * FROM pemilik_usaha ORDER BY id_pemilik ASC LIMIT 1"));

renderLayoutHeader('Staf & Toko Online', 'staf_toko');
?>

<div class="page-header">
  <div>
    <h1 class="page-title">Staf, Hierarki &amp; Toko Online</h1>
    <p class="page-subtitle">
      Kelola struktur tim (Manajer mengawasi Supplier &amp; Marketing) serta etalase Shopee &amp; Tokopedia.
    </p>
  </div>
  <div class="header-actions">
    <button type="button" class="btn btn-white" data-modal-open="modalToko">+ Toko Online</button>
    <?php if ($onlyOwner): ?>
      <button type="button" class="btn btn-dark" data-modal-open="modalStaff">+ Staf Baru</button>
    <?php endif; ?>
  </div>
</div>

<div class="bento-grid">
  <div class="bento-col">
    <section class="card">
      <div class="card-head">
        <h3 class="card-title">Daftar Staf (<?= count($staffList) ?>)</h3>
        <input type="search" class="form-control" style="max-width: 240px;"
               placeholder="Cari staf / jabatan..." oninput="filterTableRows(this, '#tblStaff')">
      </div>
      <div class="table-wrap">
        <table class="data-table" id="tblStaff">
          <thead>
            <tr>
              <th>Nama &amp; Email</th>
              <th>Jabatan</th>
              <th>Manajer</th>
              <th>Kinerja Tim</th>
              <th>Gaji</th>
              <?php if ($onlyOwner): ?><th>Aksi</th><?php endif; ?>
            </tr>
          </thead>
          <tbody>
            <?php foreach ($staffList as $s): ?>
              <tr>
                <td>
                  <div class="fw-700"><?= e($s['nama_staff']) ?></div>
                  <div class="text-muted" style="font-size: 12px;"><?= e($s['email']) ?> &middot; <?= e($s['nomor_hp']) ?></div>
                </td>
                <td>
                  <span class="pill <?= $s['jabatan'] === 'Manajer' ? 'pill-dark' : ($s['jabatan'] === 'Supplier' ? 'pill-lime' : 'pill-info') ?>">
                    <?= e($s['jabatan']) ?>
                  </span>
                </td>
                <td><?= e($s['nama_manajer'] ?: '-') ?></td>
                <td style="font-size: 12.5px;">
                  <?php if ($s['jabatan'] === 'Supplier'): ?>
                    <div class="fw-700"><?= (int) $s['jml_produk'] ?> botol dibeli</div>
                    <div class="text-muted"><?= e(formatRupiah($s['nilai_pengadaan'])) ?></div>
                  <?php elseif ($s['jabatan'] === 'Marketing'): ?>
                    <div class="fw-700"><?= (int) $s['jml_pesanan'] ?> pesanan</div>
                    <div class="text-muted"><?= e(formatRupiah($s['nilai_penjualan'])) ?></div>
                  <?php else: ?>
                    <span class="text-muted">Pengawas Tim</span>
                  <?php endif; ?>
                </td>
                <td class="fw-700"><?= $onlyOwner ? e(formatRupiah($s['gaji'])) : 'Terproteksi' ?></td>
                <?php if ($onlyOwner): ?>
                  <td>
                    <div class="flex-gap">
                      <button type="button" class="btn btn-white btn-sm"
                              onclick='openEditStaff(<?= json_encode([
                                  "id" => (int) $s["id_staff"],
                                  "nama" => $s["nama_staff"],
                                  "hp" => $s["nomor_hp"],
                                  "alamat" => $s["alamat"],
                                  "jabatan" => $s["jabatan"],
                                  "gaji" => (int) $s["gaji"],
                                  "id_manager" => $s["id_manager"] !== null ? (string) $s["id_manager"] : "",
                              ], JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT) ?>)'>
                        Edit
                      </button>
                      <form method="post" style="display:inline;" onsubmit="return confirm('Hapus staf <?= e($s['nama_staff']) ?>?');">
                        <?= csrfField() ?>
                        <input type="hidden" name="action" value="delete_staff">
                        <input type="hidden" name="id_staff" value="<?= (int) $s['id_staff'] ?>">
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
    </section>

    <section class="card">
      <div class="card-head">
        <h3 class="card-title">Toko Online (Shopee &amp; Tokopedia)</h3>
      </div>
      <div class="table-wrap">
        <table class="data-table">
          <thead>
            <tr>
              <th>Nama Toko</th>
              <th>Platform</th>
              <th>PIC Marketing</th>
              <th>URL</th>
              <th>Aksi</th>
            </tr>
          </thead>
          <tbody>
            <?php foreach ($tokoList as $t): ?>
              <tr>
                <td>
                  <div class="fw-700"><?= e($t['nama_toko']) ?></div>
                  <div class="text-muted" style="font-size: 12px;"><?= e($t['deskripsi_toko']) ?></div>
                </td>
                <td>
                  <span class="pill <?= $t['platform'] === 'Shopee' ? 'pill-warn' : 'pill-success' ?>">
                    <?= e($t['platform']) ?>
                  </span>
                </td>
                <td><?= e($t['nama_marketing']) ?></td>
                <td style="font-size: 12px;">
                  <a href="<?= e($t['url_toko']) ?>" target="_blank" rel="noopener" style="text-decoration: underline;">
                    <?= e($t['url_toko']) ?>
                  </a>
                </td>
                <td>
                  <form method="post" style="display:inline;" onsubmit="return confirm('Hapus toko <?= e($t['nama_toko']) ?>?');">
                    <?= csrfField() ?>
                    <input type="hidden" name="action" value="delete_toko">
                    <input type="hidden" name="id_toko_online" value="<?= (int) $t['id_toko_online'] ?>">
                    <button type="submit" class="btn btn-danger btn-sm">Hapus</button>
                  </form>
                </td>
              </tr>
            <?php endforeach; ?>
          </tbody>
        </table>
      </div>
    </section>
  </div>

  <div class="bento-col">
    <section class="card card-sky">
      <div class="card-head">
        <h3 class="card-title">Pemilik Usaha</h3>
        <span class="pill pill-white"><?= $onlyOwner ? 'Dapat Diedit' : 'Hanya Baca' ?></span>
      </div>

      <?php if ($pemilik): ?>
        <form method="post">
          <?= csrfField() ?>
          <input type="hidden" name="action" value="update_pemilik">
          <input type="hidden" name="id_pemilik" value="<?= (int) $pemilik['id_pemilik'] ?>">
          <div class="form-group mb-12">
            <label class="form-label">Nama Pemilik</label>
            <input class="form-control" name="nama_pemilik" value="<?= e($pemilik['nama_pemilik']) ?>" <?= $onlyOwner ? 'required' : 'readonly' ?>>
          </div>
          <div class="form-group mb-12">
            <label class="form-label">Nomor HP</label>
            <input class="form-control" name="nomor_hp" value="<?= e($pemilik['nomor_hp']) ?>" <?= $onlyOwner ? 'required' : 'readonly' ?>>
          </div>
          <div class="form-group mb-12">
            <label class="form-label">Email</label>
            <input class="form-control" value="<?= e($pemilik['email']) ?>" readonly>
          </div>
          <div class="form-group mb-12">
            <label class="form-label">Alamat</label>
            <textarea class="form-control" name="alamat" rows="2" <?= $onlyOwner ? 'required' : 'readonly' ?>><?= e($pemilik['alamat']) ?></textarea>
          </div>
          <?php if ($onlyOwner): ?>
            <button type="submit" class="btn btn-dark" style="width: 100%;">Simpan Profil Pemilik</button>
          <?php endif; ?>
        </form>
      <?php endif; ?>
    </section>
  </div>
</div>

<?php if ($onlyOwner): ?>
<div class="modal-backdrop" id="modalStaff">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Tambah Staf Baru</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="add_staff">
      <div class="form-grid">
        <div class="form-group"><label class="form-label">Nama Lengkap</label><input class="form-control" name="nama_staff" required></div>
        <div class="form-group"><label class="form-label">Nomor HP</label><input class="form-control" name="nomor_hp" required></div>
        <div class="form-group"><label class="form-label">Email Login</label><input class="form-control" type="email" name="email" required></div>
        <div class="form-group"><label class="form-label">Password Awal</label><input class="form-control" type="password" name="password" placeholder="Default: password"></div>
        <div class="form-group">
          <label class="form-label">Jabatan</label>
          <select class="form-control" name="jabatan" required>
            <option value="Marketing">Marketing</option>
            <option value="Supplier">Supplier</option>
            <option value="Manajer">Manajer</option>
          </select>
        </div>
        <div class="form-group"><label class="form-label">Gaji (Rp)</label><input class="form-control" type="number" min="1" name="gaji" required value="5500000"></div>
        <div class="form-group full">
          <label class="form-label">Manajer Pengawas (Kosongkan jika Manajer)</label>
          <select class="form-control" name="id_manager">
            <option value="">-- Tidak Ada (Khusus Manajer) --</option>
            <?php foreach ($managers as $m): ?>
              <option value="<?= (int) $m['id_staff'] ?>"><?= e($m['nama_staff']) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
        <div class="form-group full"><label class="form-label">Alamat</label><input class="form-control" name="alamat" required></div>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Simpan Staf</button></div>
    </form>
  </div>
</div>

<div class="modal-backdrop" id="modalEditStaff">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Edit Data Staf</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="edit_staff">
      <input type="hidden" name="id_staff" id="edit_st_id">
      <div class="form-grid">
        <div class="form-group"><label class="form-label">Nama Lengkap</label><input class="form-control" name="nama_staff" id="edit_st_nama" required></div>
        <div class="form-group"><label class="form-label">Nomor HP</label><input class="form-control" name="nomor_hp" id="edit_st_hp" required></div>
        <div class="form-group">
          <label class="form-label">Jabatan</label>
          <select class="form-control" name="jabatan" id="edit_st_jab" required>
            <option value="Marketing">Marketing</option>
            <option value="Supplier">Supplier</option>
            <option value="Manajer">Manajer</option>
          </select>
        </div>
        <div class="form-group"><label class="form-label">Gaji (Rp)</label><input class="form-control" type="number" min="1" name="gaji" id="edit_st_gaji" required></div>
        <div class="form-group full">
          <label class="form-label">Manajer Pengawas</label>
          <select class="form-control" name="id_manager" id="edit_st_mgr">
            <option value="">-- Tidak Ada (Khusus Manajer) --</option>
            <?php foreach ($managers as $m): ?>
              <option value="<?= (int) $m['id_staff'] ?>"><?= e($m['nama_staff']) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
        <div class="form-group full"><label class="form-label">Alamat</label><input class="form-control" name="alamat" id="edit_st_alamat" required></div>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Perbarui Staf</button></div>
    </form>
  </div>
</div>

<script>
function openEditStaff(data) {
  document.getElementById('edit_st_id').value = data.id;
  document.getElementById('edit_st_nama').value = data.nama;
  document.getElementById('edit_st_hp').value = data.hp;
  document.getElementById('edit_st_jab').value = data.jabatan;
  document.getElementById('edit_st_gaji').value = data.gaji;
  document.getElementById('edit_st_mgr').value = data.id_manager || '';
  document.getElementById('edit_st_alamat').value = data.alamat;
  document.getElementById('modalEditStaff').classList.add('open');
}
</script>
<?php endif; ?>

<div class="modal-backdrop" id="modalToko">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Tambah Toko Online</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="add_toko">
      <input type="hidden" name="id_pemilik" value="<?= (int) ($pemilik['id_pemilik'] ?? 1) ?>">
      <div class="form-grid">
        <div class="form-group"><label class="form-label">Nama Toko</label><input class="form-control" name="nama_toko" required></div>
        <div class="form-group">
          <label class="form-label">Platform</label>
          <select class="form-control" name="platform" required>
            <option value="Shopee">Shopee</option>
            <option value="Tokopedia">Tokopedia</option>
          </select>
        </div>
        <div class="form-group full"><label class="form-label">URL Toko (Unik)</label><input class="form-control" type="url" name="url_toko" required placeholder="https://shopee.co.id/..."></div>
        <div class="form-group full">
          <label class="form-label">PIC Marketing</label>
          <select class="form-control" name="id_staff_marketing" required>
            <?php foreach ($marketingStaff as $ms): ?>
              <option value="<?= (int) $ms['id_staff'] ?>"><?= e($ms['nama_staff']) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
        <div class="form-group full"><label class="form-label">Deskripsi Toko</label><input class="form-control" name="deskripsi_toko" required></div>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Simpan Toko</button></div>
    </form>
  </div>
</div>

<?php renderLayoutFooter(); ?>
