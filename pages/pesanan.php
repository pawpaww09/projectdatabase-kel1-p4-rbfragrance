<?php
require_once __DIR__ . '/../includes/layout.php';
requireRole([ROLE_PEMILIK, ROLE_MANAJER, ROLE_MARKETING]);

$canEdit = canEditOrders();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    requireValidCsrf('pages/pesanan.php');
    if (!$canEdit) {
        setFlash('error', 'Peran ' . currentRole() . ' hanya memiliki akses baca (read-only) pada modul Pesanan.');
        redirectTo('pages/pesanan.php');
    }
    $action = (string) ($_POST['action'] ?? '');

    if ($action === 'update_status') {
        $idPesanan = (int) ($_POST['id_pesanan'] ?? 0);
        $newStatus = (string) ($_POST['status_pesanan'] ?? '');
        $res = @pg_query_params($conn, "UPDATE pesanan SET status_pesanan = $1 WHERE id_pesanan = $2", array($newStatus, $idPesanan));
        if ($res) setFlash('success', "Status pesanan #$idPesanan diperbarui menjadi \"$newStatus\".");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'update_pembayaran') {
        $idPesanan   = (int) ($_POST['id_pesanan'] ?? 0);
        $statusBayar = (string) ($_POST['status_pembayaran'] ?? 'Lunas');
        $res = @pg_query_params($conn, "
            UPDATE pembayaran
               SET status_pembayaran = $1,
                   tanggal_pembayaran = CASE WHEN $2 = 'Lunas' AND tanggal_pembayaran IS NULL THEN NOW() ELSE tanggal_pembayaran END
             WHERE id_pesanan = $3
        ", array($statusBayar, $statusBayar, $idPesanan));
        if ($res) setFlash('success', "Pembayaran pesanan #$idPesanan ditandai \"$statusBayar\".");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'update_pengiriman') {
        $idPesanan = (int) ($_POST['id_pesanan'] ?? 0);
        $kurir     = trim((string) ($_POST['kurir'] ?? ''));
        $resi      = trim((string) ($_POST['nomor_resi'] ?? ''));
        $statusKrm = (string) ($_POST['status_pengiriman'] ?? 'Menunggu');

        $res = @pg_query_params($conn, "
            UPDATE pengiriman
               SET kurir = $1,
                   nomor_resi = $2,
                   status_pengiriman = $3,
                   tanggal_pengiriman = CASE WHEN $4 IN ('Dalam Perjalanan', 'Terkirim') AND tanggal_pengiriman IS NULL THEN NOW() ELSE tanggal_pengiriman END
             WHERE id_pesanan = $5
        ", array($kurir, $resi !== '' ? $resi : null, $statusKrm, $statusKrm, $idPesanan));
        if ($res) setFlash('success', "Info pengiriman pesanan #$idPesanan diperbarui.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    } elseif ($action === 'delete_pesanan') {
        $idPesanan = (int) ($_POST['id_pesanan'] ?? 0);
        $res = @pg_query_params($conn, "DELETE FROM pesanan WHERE id_pesanan = $1 AND status_pesanan = 'Dibatalkan'", array($idPesanan));
        if ($res) setFlash('success', "Pesanan #$idPesanan yang dibatalkan telah dihapus.");
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
    }

    redirectTo('pages/pesanan.php');
}

$filterStatus   = (string) ($_GET['status'] ?? '');
$filterPlatform = (string) ($_GET['platform'] ?? '');
$params         = [];
$conds          = [];
if ($filterStatus !== '') {
    $params[] = $filterStatus;
    $conds[]  = 'p.status_pesanan = $' . count($params);
}
if ($filterPlatform !== '') {
    $params[] = $filterPlatform;
    $conds[]  = 't.platform = $' . count($params);
}
$whereSql = $conds ? ('WHERE ' . implode(' AND ', $conds)) : '';

$platformSummary = pg_fetch_all(pg_query($conn, "
    SELECT t.platform,
           COUNT(DISTINCT p.id_pesanan)::INT AS jumlah_order,
           COALESCE(SUM(dp.subtotal_harga), 0)::NUMERIC(12,0) AS total_omzet
    FROM toko_online t
    LEFT JOIN pesanan p ON p.id_toko_online = t.id_toko_online AND p.status_pesanan <> 'Dibatalkan'
    LEFT JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
    GROUP BY t.platform
    ORDER BY t.platform
")) ?: [];

$sqlOrders = "
    SELECT
        p.id_pesanan,
        p.tanggal_pesanan,
        p.status_pesanan,
        pl.nama_pelanggan,
        pl.nomor_hp,
        t.nama_toko,
        t.platform,
        st.nama_staff,
        pb.metode_pembayaran,
        pb.status_pembayaran,
        pg.kurir,
        pg.nomor_resi,
        pg.status_pengiriman,
        COALESCE(SUM(dp.subtotal_harga), 0) AS total_harga,
        COALESCE(SUM(dp.jumlah_pesanan * vd.ukuran_ml), 0) AS total_ml,
        STRING_AGG(pu.nama_parfum || ' ' || vd.ukuran_ml || 'ml (x' || dp.jumlah_pesanan || ')', ', ') AS ringkasan_item
    FROM pesanan p
    JOIN pelanggan pl           ON pl.id_pelanggan = p.id_pelanggan
    JOIN toko_online t          ON t.id_toko_online = p.id_toko_online
    JOIN staff st               ON st.id_staff = p.id_staff
    LEFT JOIN pembayaran pb     ON pb.id_pesanan = p.id_pesanan
    LEFT JOIN pengiriman pg     ON pg.id_pesanan = p.id_pesanan
    LEFT JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
    LEFT JOIN varian_decant vd  ON vd.id_varian = dp.id_varian
    LEFT JOIN produk_utuh pu    ON pu.id_produk_utuh = vd.id_produk_utuh
    $whereSql
    GROUP BY p.id_pesanan, p.tanggal_pesanan, p.status_pesanan, pl.nama_pelanggan, pl.nomor_hp,
             t.nama_toko, t.platform, st.nama_staff, pb.metode_pembayaran, pb.status_pembayaran,
             pg.kurir, pg.nomor_resi, pg.status_pengiriman
    ORDER BY p.tanggal_pesanan DESC, p.id_pesanan DESC
";
$resOrders = empty($params) ? pg_query($conn, $sqlOrders) : pg_query_params($conn, $sqlOrders, $params);
$orders    = pg_fetch_all($resOrders) ?: [];

$antreanRacik = pg_fetch_all(pg_query($conn, "SELECT * FROM v_antrean_racik")) ?: [];

renderLayoutHeader('Pesanan & Antrean Racik', 'pesanan');
?>

<div class="page-header">
  <div>
    <h1 class="page-title">Pesanan &amp; Antrean Racik</h1>
    <p class="page-subtitle">
      Kelola pipeline status berurutan, kunci pembayaran sebelum kirim, resi pengiriman, dan antrean racik harian.
    </p>
  </div>
  <?php if ($canEdit): ?>
    <div class="header-actions">
      <a href="<?= e(appUrl('pages/pesanan_buat.php')) ?>" class="btn btn-dark">+ Buat Pesanan Baru</a>
    </div>
  <?php else: ?>
    <span class="pill pill-info">Mode Baca (<?= e(currentRole()) ?>)</span>
  <?php endif; ?>
</div>

<div data-tab-group>
  <div class="tabs-bar">
    <button type="button" class="tab-btn active" data-tab-target="tab-orders">Daftar Pesanan (<?= count($orders) ?>)</button>
    <button type="button" class="tab-btn" data-tab-target="tab-racik" id="antrean-racik">Antrean Racik (<?= count($antreanRacik) ?>)</button>
  </div>

  <div id="tab-orders" class="tab-panel active">
    <div class="card">
      <div class="card-head">
        <div class="flex-gap">
          <?php
          $statuses = ['', 'Menunggu Konfirmasi', 'Diproses', 'Dikirim', 'Selesai', 'Dibatalkan'];
          foreach ($statuses as $stLabel):
            $active = $filterStatus === $stLabel ? 'btn-dark' : 'btn-white';
            $q = array_filter(['status' => $stLabel, 'platform' => $filterPlatform]);
            $url = 'pages/pesanan.php' . ($q ? ('?' . http_build_query($q)) : '');
          ?>
            <a href="<?= e(appUrl($url)) ?>" class="btn btn-sm <?= $active ?>">
              <?= $stLabel === '' ? 'Semua Status' : e($stLabel) ?>
            </a>
          <?php endforeach; ?>
        </div>
        <div class="flex-gap">
          <?php foreach (['', 'Shopee', 'Tokopedia'] as $plLabel):
            $active = $filterPlatform === $plLabel ? 'btn-lime' : 'btn-white';
            $q = array_filter(['status' => $filterStatus, 'platform' => $plLabel]);
            $url = 'pages/pesanan.php' . ($q ? ('?' . http_build_query($q)) : '');
          ?>
            <a href="<?= e(appUrl($url)) ?>" class="btn btn-sm <?= $active ?>">
              <?= $plLabel === '' ? 'Semua Toko' : e($plLabel) ?>
            </a>
          <?php endforeach; ?>
          <input type="search" class="form-control" style="max-width: 200px;"
                 placeholder="Cari pelanggan / resi..." oninput="filterTableRows(this, '#tblOrders')">
        </div>
      </div>

      <div class="flex-gap mb-12">
        <?php foreach ($platformSummary as $ps): ?>
          <span class="pill <?= $ps['platform'] === 'Shopee' ? 'pill-warn' : 'pill-success' ?>">
            <?= e($ps['platform']) ?>: <?= (int) $ps['jumlah_order'] ?> order &middot; <?= e(formatRupiah($ps['total_omzet'])) ?>
          </span>
        <?php endforeach; ?>
      </div>

      <div class="table-wrap">
        <table class="data-table" id="tblOrders">
          <thead>
            <tr>
              <th>ID &amp; Tanggal</th>
              <th>Pelanggan &amp; Toko</th>
              <th>Item Decant</th>
              <th>Total</th>
              <th>Pembayaran</th>
              <th>Status &amp; Pengiriman</th>
              <?php if ($canEdit): ?><th>Aksi Pipeline</th><?php endif; ?>
            </tr>
          </thead>
          <tbody>
            <?php foreach ($orders as $o):
              $st = $o['status_pesanan'];
              $stPill = 'pill-warn';
              if ($st === 'Selesai') $stPill = 'pill-success';
              elseif ($st === 'Dikirim') $stPill = 'pill-info';
              elseif ($st === 'Diproses') $stPill = 'pill-lime';
              elseif ($st === 'Dibatalkan') $stPill = 'pill-danger';

              $nextStatus = null;
              if ($st === 'Menunggu Konfirmasi') $nextStatus = 'Diproses';
              elseif ($st === 'Diproses') $nextStatus = 'Dikirim';
              elseif ($st === 'Dikirim') $nextStatus = 'Selesai';
            ?>
              <tr>
                <td>
                  <div class="fw-700">#<?= (int) $o['id_pesanan'] ?></div>
                  <div class="text-muted" style="font-size: 11.5px;"><?= e(formatTanggal($o['tanggal_pesanan'], true)) ?></div>
                </td>
                <td>
                  <div class="fw-700"><?= e($o['nama_pelanggan']) ?></div>
                  <div class="text-muted" style="font-size: 11.5px;"><?= e($o['platform']) ?> &middot; <?= e($o['nama_toko']) ?></div>
                </td>
                <td style="max-width: 230px; font-size: 12px;">
                  <div><?= e($o['ringkasan_item'] ?: '-') ?></div>
                  <div class="text-muted"><?= (int) $o['total_ml'] ?> ml total</div>
                </td>
                <td class="fw-700"><?= e(formatRupiah($o['total_harga'])) ?></td>
                <td>
                  <div class="flex-gap">
                    <span class="pill <?= $o['status_pembayaran'] === 'Lunas' ? 'pill-success' : 'pill-warn' ?>">
                      <?= e($o['status_pembayaran'] ?: 'N/A') ?>
                    </span>
                  </div>
                  <div class="text-muted" style="font-size: 11.5px; margin-top: 3px;"><?= e($o['metode_pembayaran'] ?: '-') ?></div>
                  <?php if ($canEdit && $o['status_pembayaran'] === 'Pending' && $st !== 'Dibatalkan'): ?>
                    <form method="post" style="margin-top: 5px;">
                      <?= csrfField() ?>
                      <input type="hidden" name="action" value="update_pembayaran">
                      <input type="hidden" name="id_pesanan" value="<?= (int) $o['id_pesanan'] ?>">
                      <input type="hidden" name="status_pembayaran" value="Lunas">
                      <button type="submit" class="btn btn-lime btn-sm">Tandai Lunas</button>
                    </form>
                  <?php endif; ?>
                </td>
                <td>
                  <span class="pill <?= $stPill ?>"><?= e($st) ?></span>
                  <div class="text-muted" style="font-size: 11.5px; margin-top: 4px;">
                    <?= e($o['kurir'] ?: '-') ?> &middot; <?= e($o['nomor_resi'] ?: 'Belum ada resi') ?>
                  </div>
                </td>
                <?php if ($canEdit): ?>
                <td>
                  <div class="flex-gap">
                    <?php if ($nextStatus !== null): ?>
                      <form method="post" style="display:inline;">
                        <?= csrfField() ?>
                        <input type="hidden" name="action" value="update_status">
                        <input type="hidden" name="id_pesanan" value="<?= (int) $o['id_pesanan'] ?>">
                        <input type="hidden" name="status_pesanan" value="<?= e($nextStatus) ?>">
                        <button type="submit" class="btn btn-dark btn-sm">→ <?= e($nextStatus) ?></button>
                      </form>
                    <?php endif; ?>

                    <?php if (in_array($st, ['Menunggu Konfirmasi', 'Diproses'], true)): ?>
                      <form method="post" style="display:inline;" onsubmit="return confirm('Batalkan pesanan #<?= (int) $o['id_pesanan'] ?>? Volume ml akan dikembalikan ke botol.');">
                        <?= csrfField() ?>
                        <input type="hidden" name="action" value="update_status">
                        <input type="hidden" name="id_pesanan" value="<?= (int) $o['id_pesanan'] ?>">
                        <input type="hidden" name="status_pesanan" value="Dibatalkan">
                        <button type="submit" class="btn btn-danger btn-sm">Batal</button>
                      </form>
                    <?php elseif ($st === 'Dibatalkan'): ?>
                      <form method="post" style="display:inline;" onsubmit="return confirm('Hapus permanen pesanan #<?= (int) $o['id_pesanan'] ?>?');">
                        <?= csrfField() ?>
                        <input type="hidden" name="action" value="delete_pesanan">
                        <input type="hidden" name="id_pesanan" value="<?= (int) $o['id_pesanan'] ?>">
                        <button type="submit" class="btn btn-danger btn-sm">Hapus</button>
                      </form>
                    <?php endif; ?>

                    <button type="button" class="btn btn-white btn-sm"
                            onclick='openResiModal(<?= json_encode([
                                "id" => (int) $o["id_pesanan"],
                                "kurir" => $o["kurir"] ?? "JNE",
                                "resi" => $o["nomor_resi"] ?? "",
                                "status" => $o["status_pengiriman"] ?? "Menunggu",
                            ], JSON_HEX_TAG | JSON_HEX_APOS | JSON_HEX_QUOT) ?>)'>
                      Resi
                    </button>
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

  <div id="tab-racik" class="tab-panel">
    <div class="card">
      <div class="card-head">
        <h3 class="card-title">Rekap Antrean Racik (Status: Diproses)</h3>
        <span class="pill pill-lime"><?= count($antreanRacik) ?> jenis varian</span>
      </div>

      <?php if (empty($antreanRacik)): ?>
        <p class="text-muted">Tidak ada pesanan berstatus Diproses.</p>
      <?php else: ?>
        <div class="queue-list">
          <?php foreach ($antreanRacik as $idx => $ar): ?>
            <div class="queue-row <?= $idx === 0 ? 'is-lime' : '' ?>">
              <div class="queue-row-left">
                <div class="queue-time"><?= (int) $ar['total_ml_diracik'] ?> ml</div>
                <div>
                  <div class="queue-title"><?= e($ar['nama_parfum']) ?> &middot; <?= (int) $ar['ukuran_ml'] ?> ml</div>
                  <div class="queue-sub">
                    <?= (int) $ar['total_botol_decant'] ?> botol decant &middot;
                    <?= (int) $ar['jumlah_pesanan_diproses'] ?> pesanan (<?= e($ar['daftar_id_pesanan']) ?>)
                  </div>
                </div>
              </div>
              <span class="pill <?= $idx === 0 ? 'pill-dark' : 'pill-white' ?>">
                Sisa botol: <?= (int) $ar['sisa_volume_ml'] ?> ml
              </span>
            </div>
          <?php endforeach; ?>
        </div>
      <?php endif; ?>
    </div>
  </div>
</div>

<div class="modal-backdrop" id="modalResi">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Update Pengiriman &amp; Nomor Resi</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="update_pengiriman">
      <input type="hidden" name="id_pesanan" id="resi_id_pesanan">
      <div class="form-grid">
        <div class="form-group">
          <label class="form-label">Kurir</label>
          <input class="form-control" name="kurir" id="resi_kurir" required>
        </div>
        <div class="form-group">
          <label class="form-label">Status Pengiriman</label>
          <select class="form-control" name="status_pengiriman" id="resi_status">
            <option value="Menunggu">Menunggu</option>
            <option value="Dalam Perjalanan">Dalam Perjalanan</option>
            <option value="Terkirim">Terkirim</option>
            <option value="Retur">Retur</option>
          </select>
        </div>
        <div class="form-group full">
          <label class="form-label">Nomor Resi</label>
          <input class="form-control" name="nomor_resi" id="resi_nomor" placeholder="Mis. JP8812345678">
        </div>
      </div>
      <div class="mt-18 text-right">
        <button type="submit" class="btn btn-dark">Simpan Pengiriman</button>
      </div>
    </form>
  </div>
</div>

<script>
function openResiModal(data) {
  document.getElementById('resi_id_pesanan').value = data.id;
  document.getElementById('resi_kurir').value = data.kurir;
  document.getElementById('resi_nomor').value = data.resi;
  document.getElementById('resi_status').value = data.status;
  document.getElementById('modalResi').classList.add('open');
}
</script>

<?php renderLayoutFooter(); ?>
