<?php
require_once __DIR__ . '/../includes/layout.php';
requireRole([ROLE_PEMILIK, ROLE_MANAJER, ROLE_MARKETING]);

$canEdit = canEditCustomers();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    requireValidCsrf('pages/pelanggan.php');
    if (!$canEdit) {
        setFlash('error', 'Peran ' . currentRole() . ' hanya memiliki akses baca (read-only) pada modul Pelanggan.');
        redirectTo('pages/pelanggan.php');
    }
    $action = (string) ($_POST['action'] ?? '');

    if ($action === 'add_pelanggan') {
        $res = @pg_query_params($conn, "
            INSERT INTO pelanggan (nama_pelanggan, nomor_hp, alamat, email)
            VALUES ($1, $2, $3, $4)
        ", array(
            trim((string) ($_POST['nama_pelanggan'] ?? '')),
            trim((string) ($_POST['nomor_hp'] ?? '')),
            trim((string) ($_POST['alamat'] ?? '')),
            trim((string) ($_POST['email'] ?? '')) ?: null,
        ));
        if ($res) setFlash('success', 'Pelanggan baru berhasil ditambahkan.');
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'edit_pelanggan') {
        $res = @pg_query_params($conn, "
            UPDATE pelanggan
               SET nama_pelanggan = $1,
                   nomor_hp       = $2,
                   alamat         = $3,
                   email          = $4
             WHERE id_pelanggan   = $5
        ", array(
            trim((string) ($_POST['nama_pelanggan'] ?? '')),
            trim((string) ($_POST['nomor_hp'] ?? '')),
            trim((string) ($_POST['alamat'] ?? '')),
            trim((string) ($_POST['email'] ?? '')) ?: null,
            (int) ($_POST['id_pelanggan'] ?? 0),
        ));
        if ($res) setFlash('success', 'Data pelanggan berhasil diperbarui.');
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'delete_pelanggan') {
        $res = @pg_query_params($conn, "DELETE FROM pelanggan WHERE id_pelanggan = $1", array((int) ($_POST['id_pelanggan'] ?? 0)));
        if ($res) setFlash('success', 'Data pelanggan berhasil dihapus.');
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    }

    redirectTo('pages/pelanggan.php');
}

$pelangganList = pg_fetch_all(pg_query($conn, "
    SELECT * FROM v_profil_pelanggan
    ORDER BY total_belanja_valid DESC, nama_pelanggan ASC
")) ?: [];

renderLayoutHeader('Pelanggan', 'pelanggan');
?>

<div class="page-header">
  <div>
    <h1 class="page-title">Data Pelanggan</h1>
    <p class="page-subtitle">Kelola data pelanggan dan riwayat pesanan lintas Shopee &amp; Tokopedia.</p>
  </div>
  <?php if ($canEdit): ?>
    <div class="header-actions">
      <button type="button" class="btn btn-dark" data-modal-open="modalPelanggan">+ Pelanggan Baru</button>
    </div>
  <?php else: ?>
    <span class="pill pill-info">Mode Baca (<?= e(currentRole()) ?>)</span>
  <?php endif; ?>
</div>

<div class="card">
  <div class="card-head">
    <h3 class="card-title">Daftar Pelanggan (<?= count($pelangganList) ?>)</h3>
    <input type="search" class="form-control" style="max-width: 260px;"
           placeholder="Cari nama / nomor HP..." oninput="filterTableRows(this, '#tblPelanggan')">
  </div>

  <div class="table-wrap">
    <table class="data-table" id="tblPelanggan">
      <thead>
        <tr>
          <th>Nama</th>
          <th>Nomor HP</th>
          <th>Alamat</th>
          <th>Order Selesai</th>
          <th>Total Belanja</th>
          <?php if ($canEdit): ?><th>Aksi</th><?php endif; ?>
        </tr>
      </thead>
      <tbody>
        <?php foreach ($pelangganList as $pl): ?>
          <tr>
            <td>
              <div class="fw-700"><?= e($pl['nama_pelanggan']) ?></div>
              <div class="text-muted" style="font-size: 12px;"><?= e($pl['email'] ?: '-') ?></div>
            </td>
            <td class="fw-700"><?= e($pl['nomor_hp']) ?></td>
            <td style="max-width: 260px; font-size: 12.5px;"><?= e($pl['alamat']) ?></td>
            <td><?= (int) $pl['total_order_selesai'] ?> / <?= (int) $pl['total_semua_order'] ?></td>
            <td class="fw-700"><?= e(formatRupiah($pl['total_belanja_valid'])) ?></td>
            <?php if ($canEdit): ?>
            <td>
              <div class="flex-gap">
                <button type="button" class="btn btn-white btn-sm"
                        onclick='openEditPelanggan(<?= json_encode([
                            "id" => (int) $pl["id_pelanggan"],
                            "nama" => $pl["nama_pelanggan"],
                            "hp" => $pl["nomor_hp"],
                            "alamat" => $pl["alamat"],
                            "email" => $pl["email"] ?? "",
                        ], JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT) ?>)'>
                  Edit
                </button>
                <form method="post" style="display:inline;" onsubmit="return confirm('Hapus pelanggan <?= e($pl['nama_pelanggan']) ?>?');">
                  <?= csrfField() ?>
                  <input type="hidden" name="action" value="delete_pelanggan">
                  <input type="hidden" name="id_pelanggan" value="<?= (int) $pl['id_pelanggan'] ?>">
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

<div class="modal-backdrop" id="modalPelanggan">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Tambah Pelanggan Baru</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="add_pelanggan">
      <div class="form-grid">
        <div class="form-group"><label class="form-label">Nama Lengkap</label><input class="form-control" name="nama_pelanggan" required></div>
        <div class="form-group"><label class="form-label">Nomor HP</label><input class="form-control" name="nomor_hp" required></div>
        <div class="form-group full"><label class="form-label">Email (Opsional)</label><input class="form-control" type="email" name="email"></div>
        <div class="form-group full"><label class="form-label">Alamat</label><textarea class="form-control" name="alamat" rows="2" required></textarea></div>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Simpan</button></div>
    </form>
  </div>
</div>

<div class="modal-backdrop" id="modalEditPelanggan">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Edit Data Pelanggan</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="edit_pelanggan">
      <input type="hidden" name="id_pelanggan" id="edit_pl_id">
      <div class="form-grid">
        <div class="form-group"><label class="form-label">Nama Lengkap</label><input class="form-control" name="nama_pelanggan" id="edit_pl_nama" required></div>
        <div class="form-group"><label class="form-label">Nomor HP</label><input class="form-control" name="nomor_hp" id="edit_pl_hp" required></div>
        <div class="form-group full"><label class="form-label">Email</label><input class="form-control" type="email" name="email" id="edit_pl_email"></div>
        <div class="form-group full"><label class="form-label">Alamat</label><textarea class="form-control" name="alamat" id="edit_pl_alamat" rows="2" required></textarea></div>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Perbarui</button></div>
    </form>
  </div>
</div>

<script>
function openEditPelanggan(data) {
  document.getElementById('edit_pl_id').value = data.id;
  document.getElementById('edit_pl_nama').value = data.nama;
  document.getElementById('edit_pl_hp').value = data.hp;
  document.getElementById('edit_pl_alamat').value = data.alamat;
  document.getElementById('edit_pl_email').value = data.email || '';
  document.getElementById('modalEditPelanggan').classList.add('open');
}
</script>

<?php renderLayoutFooter(); ?>
