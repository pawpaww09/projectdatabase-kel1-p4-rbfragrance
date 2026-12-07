<?php
require_once __DIR__ . '/../includes/layout.php';
requireRole([ROLE_PEMILIK, ROLE_MANAJER]);

$user      = currentUser();
$isOwner   = isPemilik();

if ($isOwner) {

    $bizStats = pg_fetch_assoc(pg_query($conn, "
        SELECT
            (SELECT COALESCE(SUM(dp.subtotal_harga), 0)
               FROM detail_pesanan dp
               JOIN pesanan p ON p.id_pesanan = dp.id_pesanan
              WHERE p.status_pesanan <> 'Dibatalkan') AS total_omzet,
            (SELECT COUNT(*) FROM pesanan WHERE status_pesanan = 'Selesai') AS order_selesai,
            (SELECT COUNT(*) FROM staff) AS total_staff,
            (SELECT COUNT(*) FROM toko_online) AS total_toko
    ")) ?: ['total_omzet' => 0, 'order_selesai' => 0, 'total_staff' => 0, 'total_toko' => 0];

    $platformStats = pg_fetch_all(pg_query($conn, "
        SELECT t.platform,
               COUNT(DISTINCT p.id_pesanan)::INT AS jumlah_order,
               COALESCE(SUM(dp.subtotal_harga), 0)::NUMERIC(12,0) AS total_omzet
        FROM toko_online t
        LEFT JOIN pesanan p ON p.id_toko_online = t.id_toko_online AND p.status_pesanan <> 'Dibatalkan'
        LEFT JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
        GROUP BY t.platform
        ORDER BY t.platform
    ")) ?: [];

    $teamSummary = pg_fetch_all(pg_query($conn, "
        SELECT s.nama_staff, s.jabatan,
               COALESCE(sup.jml_produk, 0) AS jml_produk,
               COALESCE(mkt.jml_pesanan, 0) AS jml_pesanan,
               COALESCE(mkt.nilai_penjualan, 0) AS nilai_penjualan
        FROM staff s
        LEFT JOIN (
            SELECT id_staff, COUNT(*)::INT AS jml_produk FROM produk_utuh GROUP BY id_staff
        ) sup ON sup.id_staff = s.id_staff
        LEFT JOIN (
            SELECT p.id_staff, COUNT(DISTINCT p.id_pesanan)::INT AS jml_pesanan,
                   COALESCE(SUM(dp.subtotal_harga), 0)::NUMERIC(12,0) AS nilai_penjualan
            FROM pesanan p
            LEFT JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
            WHERE p.status_pesanan <> 'Dibatalkan'
            GROUP BY p.id_staff
        ) mkt ON mkt.id_staff = s.id_staff
        ORDER BY CASE s.jabatan WHEN 'Manajer' THEN 1 WHEN 'Supplier' THEN 2 ELSE 3 END, s.nama_staff
    ")) ?: [];

    $platLabels = array_column($platformStats, 'platform');
    $platOmzet  = array_map('floatval', array_column($platformStats, 'total_omzet'));
} else {

    $resTop = pg_query($conn, "
        SELECT
            pu.nama_parfum,
            pu.merk,
            vd.ukuran_ml,
            SUM(dp.jumlah_pesanan)::INT                 AS total_unit,
            SUM(dp.jumlah_pesanan * vd.ukuran_ml)::INT  AS total_ml,
            COALESCE(SUM(dp.subtotal_harga), 0)::NUMERIC(12,0) AS total_omzet
        FROM detail_pesanan dp
        JOIN pesanan p        ON p.id_pesanan = dp.id_pesanan
        JOIN varian_decant vd ON vd.id_varian = dp.id_varian
        JOIN produk_utuh pu   ON pu.id_produk_utuh = vd.id_produk_utuh
        WHERE p.status_pesanan <> 'Dibatalkan'
        GROUP BY pu.nama_parfum, pu.merk, vd.ukuran_ml
        ORDER BY total_unit DESC, total_ml DESC
        LIMIT 6
    ");
    $topDecants = pg_fetch_all($resTop) ?: [];
    $topOne     = $topDecants[0] ?? null;

    $resSize = pg_query($conn, "
        SELECT
            vd.ukuran_ml,
            SUM(dp.jumlah_pesanan)::INT                AS total_unit,
            SUM(dp.jumlah_pesanan * vd.ukuran_ml)::INT AS total_ml
        FROM detail_pesanan dp
        JOIN pesanan p        ON p.id_pesanan = dp.id_pesanan
        JOIN varian_decant vd ON vd.id_varian = dp.id_varian
        WHERE p.status_pesanan <> 'Dibatalkan'
        GROUP BY vd.ukuran_ml
        ORDER BY total_unit DESC
    ");
    $sizeStats     = pg_fetch_all($resSize) ?: [];
    $totalAllUnits = array_sum(array_map('intval', array_column($sizeStats, 'total_unit')));
    $totalAllMl    = array_sum(array_map('intval', array_column($sizeStats, 'total_ml')));
    $topSize       = $sizeStats[0] ?? null;

    $resRec = pg_query($conn, "
        WITH jual_parfum AS (
            SELECT
                pu.nama_parfum,
                SUM(dp.jumlah_pesanan)::INT AS unit_terjual,
                SUM(dp.jumlah_pesanan * vd.ukuran_ml)::INT AS ml_terjual
            FROM detail_pesanan dp
            JOIN pesanan p        ON p.id_pesanan = dp.id_pesanan
            JOIN varian_decant vd ON vd.id_varian = dp.id_varian
            JOIN produk_utuh pu   ON pu.id_produk_utuh = vd.id_produk_utuh
            WHERE p.status_pesanan <> 'Dibatalkan'
            GROUP BY pu.nama_parfum
        ),
        stok_parfum AS (
            SELECT nama_parfum, SUM(sisa_volume_ml)::INT AS total_sisa_ml
            FROM produk_utuh
            WHERE status_verifikasi = 'Terverifikasi'
            GROUP BY nama_parfum
        )
        SELECT
            j.nama_parfum,
            j.unit_terjual,
            j.ml_terjual,
            COALESCE(s.total_sisa_ml, 0) AS total_sisa_ml
        FROM jual_parfum j
        LEFT JOIN stok_parfum s ON s.nama_parfum = j.nama_parfum
        ORDER BY j.unit_terjual DESC, total_sisa_ml ASC
        LIMIT 5
    ");
    $restockRecs = pg_fetch_all($resRec) ?: [];

    $resAlert       = pg_query($conn, "SELECT COUNT(*) AS jml FROM v_stok_kritis WHERE status_alert IN ('Kritis', 'Menipis')");
    $stokAlertCount = (int) (pg_fetch_assoc($resAlert)['jml'] ?? 0);

    $chartLabels = array_map(fn($r) => $r['nama_parfum'] . ' (' . (int) $r['ukuran_ml'] . 'ml)', $topDecants);
    $chartUnits  = array_map(fn($r) => (int) $r['total_unit'], $topDecants);
}

renderLayoutHeader('Dashboard', 'dashboard', true);
?>

<?php if ($isOwner): ?>

<div class="page-header">
  <div>
    <h1 class="page-title">Dashboard Pemilik</h1>
    <p class="page-subtitle">Ringkasan pendapatan, performa toko online, dan kinerja tim.</p>
  </div>
  <div class="header-actions">
    <a href="<?= e(appUrl('pages/staf_toko.php')) ?>" class="btn btn-dark">Kelola Staf &amp; Toko</a>
  </div>
</div>

<div class="bento-grid">
  <div class="bento-col">
    <section class="card card-hero">
      <div class="flex-between" style="margin-bottom: 10px;">
        <span class="pill pill-white">Ringkasan Pemilik Usaha</span>
        <span class="pill pill-white"><?= e($user['role']) ?></span>
      </div>
      <h2 style="margin: 0 0 6px; font-size: 22px; font-weight: 700;">
        Total Pendapatan Valid: <?= e(formatRupiah($bizStats['total_omzet'])) ?>
      </h2>
      <p class="text-secondary" style="margin: 0 0 16px; font-size: 13.5px;">
        Dikelola oleh <?= (int) $bizStats['total_staff'] ?> staf pada <?= (int) $bizStats['total_toko'] ?> toko online (Shopee &amp; Tokopedia).
      </p>
      <div class="flex-gap">
        <a href="<?= e(appUrl('pages/staf_toko.php')) ?>" class="btn btn-lime btn-sm">Kelola Staf &amp; Toko</a>
        <a href="<?= e(appUrl('pages/pesanan.php')) ?>" class="btn btn-white btn-sm">Pantau Pesanan</a>
      </div>
    </section>

    <section class="kpi-row">
      <div class="kpi-card">
        <div class="kpi-top"><span class="kpi-icon">Rp</span><span class="pill pill-lime">Total</span></div>
        <div class="kpi-value"><?= e(formatRupiah($bizStats['total_omzet'])) ?></div>
        <div class="kpi-label">Pendapatan penjualan valid</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-top"><span class="kpi-icon">#</span><span class="pill pill-muted">Selesai</span></div>
        <div class="kpi-value"><?= (int) $bizStats['order_selesai'] ?></div>
        <div class="kpi-label">Pesanan berstatus Selesai</div>
      </div>
      <div class="kpi-card">
        <div class="kpi-top"><span class="kpi-icon">T</span><span class="pill pill-info"><?= (int) $bizStats['total_staff'] ?> Staf</span></div>
        <div class="kpi-value"><?= (int) $bizStats['total_toko'] ?></div>
        <div class="kpi-label">Toko online aktif</div>
      </div>
    </section>

    <section class="card">
      <div class="card-head">
        <h3 class="card-title">Pendapatan per Platform Toko Online</h3>
        <span class="pill pill-muted">Shopee vs Tokopedia</span>
      </div>
      <div style="height: 220px; position: relative;">
        <canvas id="platformChart"></canvas>
      </div>
    </section>
  </div>

  <div class="bento-col">
    <section class="card">
      <div class="card-head">
        <h3 class="card-title">Ringkasan Kinerja Tim</h3>
        <a href="<?= e(appUrl('pages/staf_toko.php')) ?>" class="btn btn-white btn-sm">Detail</a>
      </div>
      <div class="queue-list">
        <?php foreach ($teamSummary as $ts): ?>
          <div class="queue-row">
            <div>
              <div class="queue-title"><?= e($ts['nama_staff']) ?></div>
              <div class="queue-sub">
                <?php if ($ts['jabatan'] === 'Supplier'): ?>
                  <?= (int) $ts['jml_produk'] ?> botol diinput
                <?php elseif ($ts['jabatan'] === 'Marketing'): ?>
                  <?= (int) $ts['jml_pesanan'] ?> pesanan &middot; <?= e(formatRupiah($ts['nilai_penjualan'])) ?>
                <?php else: ?>
                  Manajer Pengawas Operasional
                <?php endif; ?>
              </div>
            </div>
            <span class="pill <?= $ts['jabatan'] === 'Manajer' ? 'pill-dark' : ($ts['jabatan'] === 'Supplier' ? 'pill-lime' : 'pill-info') ?>">
              <?= e($ts['jabatan']) ?>
            </span>
          </div>
        <?php endforeach; ?>
      </div>
    </section>
  </div>
</div>

<script>
(function () {
  const ctx = document.getElementById('platformChart');
  if (!ctx || typeof Chart === 'undefined') return;
  new Chart(ctx, {
    type: 'bar',
    data: {
      labels: <?= json_encode($platLabels, JSON_UNESCAPED_UNICODE) ?>,
      datasets: [{
        label: 'Pendapatan (Rp)',
        data: <?= json_encode($platOmzet) ?>,
        backgroundColor: ['#14151a', '#c8f934'],
        borderRadius: 10
      }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: false } },
      scales: {
        x: { grid: { display: false } },
        y: { ticks: { callback: val => 'Rp ' + Number(val).toLocaleString('id-ID') } }
      }
    }
  });
})();
</script>

<?php else: ?>

<div class="page-header">
  <div>
    <h1 class="page-title">Dashboard Manajer</h1>
    <p class="page-subtitle">Analisis decant paling laris untuk prioritas restock.</p>
  </div>

  <div class="header-actions">
    <a href="<?= e(appUrl('pages/supply.php')) ?>" class="btn btn-dark">+ Restock Produk Utuh</a>
  </div>
</div>

<div class="bento-grid">
  <div class="bento-col">
    <section class="card card-hero">
      <div class="flex-between" style="margin-bottom: 10px;">
        <span class="pill pill-white">Prioritas Restock #1</span>
        <span class="pill pill-white"><?= e($user['role']) ?></span>
      </div>

      <?php if ($topOne): ?>
        <h2 style="margin: 0 0 6px; font-size: 22px; font-weight: 700; letter-spacing: -0.02em;">
          <?= e($topOne['nama_parfum']) ?> &middot; Varian <?= (int) $topOne['ukuran_ml'] ?> ml
        </h2>
        <p class="text-secondary" style="margin: 0 0 16px; font-size: 13.5px;">
          Decant paling laris dengan <strong><?= (int) $topOne['total_unit'] ?> botol terjual</strong>
          (<?= (int) $topOne['total_ml'] ?> ml) &mdash; prioritaskan untuk restock lebih banyak.
        </p>
      <?php else: ?>
        <h2 style="margin: 0 0 6px; font-size: 22px; font-weight: 700;">Belum Ada Data Penjualan Decant</h2>
      <?php endif; ?>

      <div class="flex-gap">
        <a href="<?= e(appUrl('pages/supply.php')) ?>" class="btn btn-lime btn-sm">Cek Sisa Stok &amp; Restock</a>
        <?php if (canManageOrders()): ?>
          <a href="<?= e(appUrl('pages/pesanan.php')) ?>" class="btn btn-white btn-sm">Lihat Pesanan</a>
        <?php endif; ?>
      </div>
    </section>

    <section class="kpi-row">
      <div class="kpi-card">
        <div class="kpi-top">
          <span class="kpi-icon">ml</span>
          <span class="pill pill-lime">Terlaris</span>
        </div>
        <div class="kpi-value"><?= $topSize ? (int) $topSize['ukuran_ml'] . ' ml' : '-' ?></div>
        <div class="kpi-label">
          <?= $topSize ? (int) $topSize['total_unit'] . ' botol terjual paling banyak' : 'Ukuran paling diminati' ?>
        </div>
      </div>

      <div class="kpi-card">
        <div class="kpi-top">
          <span class="kpi-icon">#</span>
          <span class="pill pill-muted"><?= $totalAllMl ?> ml</span>
        </div>
        <div class="kpi-value"><?= $totalAllUnits ?></div>
        <div class="kpi-label">Total botol decant terjual</div>
      </div>

      <div class="kpi-card">
        <div class="kpi-top">
          <span class="kpi-icon">!</span>
          <span class="pill <?= $stokAlertCount > 0 ? 'pill-danger' : 'pill-lime' ?>">
            <?= $stokAlertCount > 0 ? 'Segera Restock' : 'Aman' ?>
          </span>
        </div>
        <div class="kpi-value"><?= $stokAlertCount ?></div>
        <div class="kpi-label">Botol stok &lt; 30 ml</div>
      </div>
    </section>

    <section class="card">
      <div class="card-head">
        <div>
          <h3 class="card-title">Peringkat Varian Decant Paling Laris</h3>
          <span class="text-muted" style="font-size: 12px;">Berdasarkan jumlah botol terjual (acuan restock)</span>
        </div>
        <span class="pill pill-lime">Top 6 Varian</span>
      </div>
      <div style="height: 250px; position: relative;">
        <canvas id="topDecantChart"></canvas>
      </div>
    </section>
  </div>

  <div class="bento-col">
    <section class="card">
      <div class="card-head">
        <h3 class="card-title">Prioritas Restock Parfum</h3>
        <a href="<?= e(appUrl('pages/supply.php')) ?>" class="btn btn-white btn-sm">Stok</a>
      </div>

      <div class="queue-list">
        <?php foreach ($restockRecs as $idx => $rec):
          $sisa = (int) $rec['total_sisa_ml'];
          $needMore = $sisa < 30;
        ?>
          <div class="queue-row <?= $idx === 0 ? 'is-lime' : '' ?>">
            <div>
              <div class="queue-title"><?= e($rec['nama_parfum']) ?></div>
              <div class="queue-sub">
                Terjual <?= (int) $rec['unit_terjual'] ?> botol (<?= (int) $rec['ml_terjual'] ?> ml) &middot;
                Sisa <?= $sisa ?> ml
              </div>
            </div>
            <span class="pill <?= $idx === 0 ? 'pill-dark' : ($needMore ? 'pill-danger' : 'pill-white') ?>">
              <?= $needMore ? 'Restock Banyak' : 'Laris' ?>
            </span>
          </div>
        <?php endforeach; ?>
      </div>
    </section>

    <section class="card">
      <div class="card-head">
        <h3 class="card-title">Peminat per Ukuran Decant</h3>
        <span class="pill pill-muted">2 / 5 / 10 ml</span>
      </div>

      <div class="queue-list">
        <?php foreach ($sizeStats as $sz):
          $pct = $totalAllUnits > 0 ? round(((int) $sz['total_unit'] / $totalAllUnits) * 100) : 0;
        ?>
          <div class="queue-row">
            <div>
              <div class="queue-title">Ukuran <?= (int) $sz['ukuran_ml'] ?> ml</div>
              <div class="queue-sub"><?= (int) $sz['total_unit'] ?> botol &middot; <?= (int) $sz['total_ml'] ?> ml</div>
            </div>
            <span class="pill pill-lime"><?= $pct ?>%</span>
          </div>
        <?php endforeach; ?>
      </div>
    </section>
  </div>
</div>

<script>
(function () {
  const ctx = document.getElementById('topDecantChart');
  if (!ctx || typeof Chart === 'undefined') return;

  const units = <?= json_encode($chartUnits) ?>;
  const colors = units.map((_, i) => i === 0 ? '#c8f934' : '#14151a');

  new Chart(ctx, {
    type: 'bar',
    data: {
      labels: <?= json_encode($chartLabels, JSON_UNESCAPED_UNICODE) ?>,
      datasets: [{
        label: 'Botol Terjual',
        data: units,
        backgroundColor: colors,
        borderRadius: 8
      }]
    },
    options: {
      indexAxis: 'y',
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: false } },
      scales: {
        x: { beginAtZero: true, ticks: { stepSize: 1 } },
        y: { grid: { display: false } }
      }
    }
  });
})();
</script>
<?php endif; ?>

<?php renderLayoutFooter(); ?>
