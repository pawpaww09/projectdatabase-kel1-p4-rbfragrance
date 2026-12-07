<?php
require_once __DIR__ . '/../includes/layout.php';
requireRole([ROLE_MANAJER, ROLE_MARKETING]);

$staffId = currentStaffId();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    requireValidCsrf('pages/pesanan_buat.php');
    $action = (string) ($_POST['action'] ?? 'create_order');

    if ($action === 'quick_pelanggan') {
        $res = @pg_query_params($conn, "
            INSERT INTO pelanggan (nama_pelanggan, nomor_hp, alamat, email)
            VALUES ($1, $2, $3, $4)
        ", array(
            trim((string) ($_POST['nama_pelanggan'] ?? '')),
            trim((string) ($_POST['nomor_hp'] ?? '')),
            trim((string) ($_POST['alamat'] ?? '')),
            trim((string) ($_POST['email'] ?? '')) ?: null,
        ));
        if ($res) setFlash('success', 'Pelanggan baru berhasil ditambahkan dan siap dipilih.');
        else setFlash('error', parsePgErrorMsg(pg_last_error($conn)));
        redirectTo('pages/pesanan_buat.php');
    }

    if ($action === 'create_order') {
        $idPelanggan = (int) ($_POST['id_pelanggan'] ?? 0);
        $idToko      = (int) ($_POST['id_toko_online'] ?? 0);
        $picId       = $staffId ?? (int) ($_POST['id_staff'] ?? 0);
        $metode      = (string) ($_POST['metode_pembayaran'] ?? 'Transfer Bank');
        $statusBayar = (string) ($_POST['status_pembayaran'] ?? 'Pending');
        $kurir       = trim((string) ($_POST['kurir'] ?? 'JNE'));

        $varianIds = $_POST['id_varian'] ?? [];
        $qtys      = $_POST['jumlah_pesanan'] ?? [];

        if (!is_array($varianIds) || count($varianIds) === 0) {
            setFlash('error', 'Minimal pilih 1 item varian decant.');
            redirectTo('pages/pesanan_buat.php');
        }

        pg_query($conn, "BEGIN");
        $ok      = true;
        $errMsg  = '';
        $orderId = 0;

        $resP = @pg_query_params($conn, "
            INSERT INTO pesanan (tanggal_pesanan, status_pesanan, id_pelanggan, id_toko_online, id_staff)
            VALUES (NOW(), 'Menunggu Konfirmasi', $1, $2, $3)
            RETURNING id_pesanan
        ", array($idPelanggan, $idToko, $picId));

        if (!$resP) {
            $ok = false;
            $errMsg = parsePgErrorMsg(pg_last_error($conn));
        } else {
            $orderId = (int) (pg_fetch_assoc($resP)['id_pesanan'] ?? 0);

            foreach ($varianIds as $idx => $vRaw) {
                $vId = (int) $vRaw;
                $qty = (int) ($qtys[$idx] ?? 0);
                if ($vId <= 0 || $qty <= 0) continue;

                $resH  = @pg_query_params($conn, "SELECT harga_jual FROM varian_decant WHERE id_varian = $1", array($vId));
                $rowH  = $resH ? pg_fetch_assoc($resH) : false;
                $harga = (int) ($rowH['harga_jual'] ?? 0);
                if ($harga <= 0) {
                    $ok = false;
                    $errMsg = "Varian #$vId tidak ditemukan.";
                    break;
                }

                $resDet = @pg_query_params($conn, "
                    INSERT INTO detail_pesanan (id_pesanan, id_varian, jumlah_pesanan, subtotal_harga)
                    VALUES ($1, $2, $3, $4)
                ", array($orderId, $vId, $qty, $harga * $qty));

                if (!$resDet) {
                    $ok = false;
                    $errMsg = parsePgErrorMsg(pg_last_error($conn));
                    break;
                }
            }

            if ($ok) {
                $resPay = @pg_query_params($conn, "
                    INSERT INTO pembayaran (tanggal_pembayaran, metode_pembayaran, status_pembayaran, id_pesanan)
                    VALUES ($1, $2, $3, $4)
                ", array(
                    $statusBayar === 'Lunas' ? date('Y-m-d H:i:s') : null,
                    $metode,
                    $statusBayar,
                    $orderId,
                ));
                if (!$resPay) {
                    $ok = false;
                    $errMsg = parsePgErrorMsg(pg_last_error($conn));
                }
            }

            if ($ok) {
                $resShip = @pg_query_params($conn, "
                    INSERT INTO pengiriman (tanggal_pengiriman, kurir, nomor_resi, status_pengiriman, id_pesanan)
                    VALUES (NULL, $1, NULL, 'Menunggu', $2)
                ", array($kurir, $orderId));
                if (!$resShip) {
                    $ok = false;
                    $errMsg = parsePgErrorMsg(pg_last_error($conn));
                }
            }
        }

        if ($ok) {
            pg_query($conn, "COMMIT");
            setFlash('success', "Pesanan #$orderId berhasil dibuat dan volume ml botol otomatis terpotong.");
            redirectTo('pages/pesanan.php');
        } else {
            pg_query($conn, "ROLLBACK");
            setFlash('error', $errMsg);
            redirectTo('pages/pesanan_buat.php');
        }
    }
}

$pelangganList = pg_fetch_all(pg_query($conn, "SELECT id_pelanggan, nama_pelanggan, nomor_hp FROM pelanggan ORDER BY nama_pelanggan")) ?: [];
$tokoList      = pg_fetch_all(pg_query($conn, "SELECT id_toko_online, nama_toko, platform FROM toko_online ORDER BY platform, nama_toko")) ?: [];
$staffList     = pg_fetch_all(pg_query($conn, "SELECT id_staff, nama_staff, jabatan FROM staff ORDER BY nama_staff")) ?: [];
$varianList    = pg_fetch_all(pg_query($conn, "
    SELECT vd.id_varian, vd.ukuran_ml, vd.harga_jual,
           pu.id_produk_utuh, pu.nama_parfum, pu.sisa_volume_ml
    FROM varian_decant vd
    JOIN produk_utuh pu ON pu.id_produk_utuh = vd.id_produk_utuh
    WHERE pu.status_verifikasi = 'Terverifikasi'
      AND pu.sisa_volume_ml > 0
    ORDER BY pu.nama_parfum ASC, vd.ukuran_ml ASC
")) ?: [];

renderLayoutHeader('Buat Pesanan Baru', 'pesanan');
?>

<div class="page-header">
  <div>
    <h1 class="page-title">Buat Pesanan Multi-Item</h1>
    <p class="page-subtitle">
      Transaksi atomik (Pesanan + Detail + Pembayaran + Pengiriman) dengan pemotongan volume otomatis via Trigger.
    </p>
  </div>
  <div class="header-actions">
    <button type="button" class="btn btn-white" data-modal-open="modalQuickPelanggan">+ Pelanggan Baru</button>
    <a href="<?= e(appUrl('pages/pesanan.php')) ?>" class="btn btn-white">Kembali</a>
  </div>
</div>

<form method="post" class="card">
  <?= csrfField() ?>
  <input type="hidden" name="action" value="create_order">

  <div class="form-grid">
    <div class="form-group">
      <label class="form-label">Pelanggan</label>
      <select class="form-control" name="id_pelanggan" required>
        <?php foreach ($pelangganList as $pl): ?>
          <option value="<?= (int) $pl['id_pelanggan'] ?>">
            <?= e($pl['nama_pelanggan']) ?> (<?= e($pl['nomor_hp']) ?>)
          </option>
        <?php endforeach; ?>
      </select>
    </div>

    <div class="form-group">
      <label class="form-label">Toko Online</label>
      <select class="form-control" name="id_toko_online" required>
        <?php foreach ($tokoList as $t): ?>
          <option value="<?= (int) $t['id_toko_online'] ?>">
            [<?= e($t['platform']) ?>] <?= e($t['nama_toko']) ?>
          </option>
        <?php endforeach; ?>
      </select>
    </div>

    <div class="form-group">
      <label class="form-label">Metode Pembayaran</label>
      <select class="form-control" name="metode_pembayaran" required>
        <option value="Transfer Bank">Transfer Bank</option>
        <option value="E-Wallet">E-Wallet</option>
        <option value="COD">COD</option>
      </select>
    </div>

    <div class="form-group">
      <label class="form-label">Status Pembayaran Awal</label>
      <select class="form-control" name="status_pembayaran" required>
        <option value="Pending">Pending</option>
        <option value="Lunas">Lunas</option>
      </select>
    </div>

    <div class="form-group">
      <label class="form-label">Kurir</label>
      <input class="form-control" name="kurir" required value="J&T Express">
    </div>

    <?php if ($staffId === null): ?>
      <div class="form-group">
        <label class="form-label">Staf Penanggung Jawab</label>
        <select class="form-control" name="id_staff" required>
          <?php foreach ($staffList as $st): ?>
            <option value="<?= (int) $st['id_staff'] ?>"><?= e($st['nama_staff']) ?> (<?= e($st['jabatan']) ?>)</option>
          <?php endforeach; ?>
        </select>
      </div>
    <?php endif; ?>
  </div>

  <div class="mt-18" style="padding-top: 16px; border-top: 1px solid var(--border-soft);">
    <div class="flex-between mb-12">
      <h3 class="card-title">Item Varian Decant</h3>
      <button type="button" class="btn btn-white btn-sm" onclick="addItemRow()">+ Tambah Baris</button>
    </div>

    <div id="itemsContainer" class="queue-list">
      <div class="queue-row item-row">
        <div class="form-grid" style="width: 100%; grid-template-columns: 2.2fr 0.8fr 1fr auto; align-items: end;">
          <div class="form-group">
            <label class="form-label">Varian Decant</label>
            <select class="form-control item-varian" name="id_varian[]" onchange="recalcOrder()" required>
              <?php foreach ($varianList as $v): ?>
                <option value="<?= (int) $v['id_varian'] ?>"
                        data-harga="<?= (int) $v['harga_jual'] ?>"
                        data-ml="<?= (int) $v['ukuran_ml'] ?>">
                  <?= e($v['nama_parfum']) ?> — <?= (int) $v['ukuran_ml'] ?> ml (<?= e(formatRupiah($v['harga_jual'])) ?>, sisa <?= (int) $v['sisa_volume_ml'] ?> ml)
                </option>
              <?php endforeach; ?>
            </select>
          </div>
          <div class="form-group">
            <label class="form-label">Jumlah</label>
            <input class="form-control item-qty" type="number" name="jumlah_pesanan[]" min="1" value="1" oninput="recalcOrder()" required>
          </div>
          <div class="form-group">
            <label class="form-label">Subtotal</label>
            <div class="form-control item-sub" style="background: var(--bg-subtle); font-weight: 700;">Rp 0</div>
          </div>
          <button type="button" class="btn btn-danger btn-sm" onclick="removeItemRow(this)">Hapus</button>
        </div>
      </div>
    </div>

    <div class="flex-between mt-18">
      <div>
        <span class="text-secondary">Estimasi Total:</span>
        <strong id="orderTotalRp" style="font-size: 20px; margin-left: 8px;">Rp 0</strong>
        <span id="orderTotalMl" class="pill pill-lime" style="margin-left: 8px;">0 ml</span>
      </div>
      <button type="submit" class="btn btn-dark">Simpan Pesanan</button>
    </div>
  </div>
</form>

<div class="modal-backdrop" id="modalQuickPelanggan">
  <div class="modal-card">
    <div class="modal-head">
      <h3 class="card-title">Pelanggan Baru Cepat</h3>
      <button type="button" class="btn btn-white btn-sm" data-modal-close>Tutup</button>
    </div>
    <form method="post">
      <?= csrfField() ?>
      <input type="hidden" name="action" value="quick_pelanggan">
      <div class="form-grid">
        <div class="form-group"><label class="form-label">Nama Lengkap</label><input class="form-control" name="nama_pelanggan" required></div>
        <div class="form-group"><label class="form-label">Nomor HP</label><input class="form-control" name="nomor_hp" required></div>
        <div class="form-group full"><label class="form-label">Email (Opsional)</label><input class="form-control" type="email" name="email"></div>
        <div class="form-group full"><label class="form-label">Alamat</label><textarea class="form-control" name="alamat" rows="2" required></textarea></div>
      </div>
      <div class="mt-18 text-right"><button type="submit" class="btn btn-dark">Simpan Pelanggan</button></div>
    </form>
  </div>
</div>

<script>
function recalcOrder() {
  let totalRp = 0;
  let totalMl = 0;

  document.querySelectorAll('.item-row').forEach(function (row) {
    const sel = row.querySelector('.item-varian');
    const qtyInput = row.querySelector('.item-qty');
    const subEl = row.querySelector('.item-sub');

    const opt = sel.options[sel.selectedIndex];
    const harga = Number(opt ? opt.getAttribute('data-harga') : 0);
    const ml = Number(opt ? opt.getAttribute('data-ml') : 0);
    const qty = Math.max(0, Number(qtyInput.value || 0));

    const sub = harga * qty;
    totalRp += sub;
    totalMl += ml * qty;
    subEl.textContent = 'Rp ' + sub.toLocaleString('id-ID');
  });

  document.getElementById('orderTotalRp').textContent = 'Rp ' + totalRp.toLocaleString('id-ID');
  document.getElementById('orderTotalMl').textContent = totalMl + ' ml';
}

function addItemRow() {
  const container = document.getElementById('itemsContainer');
  const first = container.querySelector('.item-row');
  const clone = first.cloneNode(true);
  clone.querySelector('.item-qty').value = 1;
  container.appendChild(clone);
  recalcOrder();
}

function removeItemRow(btn) {
  const rows = document.querySelectorAll('.item-row');
  if (rows.length <= 1) return;
  btn.closest('.item-row').remove();
  recalcOrder();
}

document.addEventListener('DOMContentLoaded', recalcOrder);
</script>

<?php renderLayoutFooter(); ?>
