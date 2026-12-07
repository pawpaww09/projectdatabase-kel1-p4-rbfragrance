<?php
require_once __DIR__ . '/../config/auth.php';

function renderLayoutHeader(string $pageTitle, string $activeNav = 'dashboard', bool $loadChartJs = false): void
{
    $user     = currentUser();
    $role     = $user['role'] ?? '';
    $nama     = $user['nama'] ?? 'Pengguna';
    $initials = strtoupper(substr(preg_replace('/[^A-Za-z]/', '', $nama) ?: 'RB', 0, 2));
    $flash    = getFlash();

    $navItems = [
        ['key' => 'dashboard', 'label' => 'Dashboard',     'href' => 'pages/dashboard.php', 'show' => canViewDashboard()],
        ['key' => 'supply',    'label' => 'Supply & Stok', 'href' => 'pages/supply.php',    'show' => canViewSupply()],
        ['key' => 'pesanan',   'label' => 'Pesanan',       'href' => 'pages/pesanan.php',   'show' => canManageOrders()],
        ['key' => 'pelanggan', 'label' => 'Pelanggan',     'href' => 'pages/pelanggan.php', 'show' => canManageCustomers()],
        ['key' => 'staf_toko', 'label' => 'Staf & Toko',   'href' => 'pages/staf_toko.php', 'show' => canManageStaffAndStores()],
    ];
    ?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><?= e($pageTitle) ?> — RbFragrance</title>
  <link rel="stylesheet" href="<?= e(appUrl('assets/css/style.css')) ?>">
  <?php if ($loadChartJs): ?>
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
  <?php endif; ?>
</head>
<body>
  <div class="app-shell">
    <header class="topbar">
      <a href="<?= e(appUrl(defaultHomePath())) ?>" class="brand">
        <span class="brand-mark">Rb</span>
        <span>RbFragrance</span>
      </a>

      <nav class="nav-pill-group" aria-label="Navigasi Utama">
        <?php foreach ($navItems as $item): ?>
          <?php if ($item['show']): ?>
            <a href="<?= e(appUrl($item['href'])) ?>"
               class="nav-pill <?= $activeNav === $item['key'] ? 'active' : '' ?>">
              <?= e($item['label']) ?>
            </a>
          <?php endif; ?>
        <?php endforeach; ?>
      </nav>

      <div class="topbar-right">
        <div class="user-chip">
          <div class="user-avatar"><?= e($initials) ?></div>
          <div class="user-meta">
            <span class="user-name"><?= e($nama) ?></span>
            <span class="user-role"><?= e($role) ?></span>
          </div>
        </div>

        <a href="<?= e(appUrl('pages/logout.php')) ?>" class="logout-link">Keluar</a>
      </div>
    </header>

    <?php if ($flash): ?>
      <div class="alert alert-<?= e($flash['type']) ?>" role="alert">
        <span><?= e($flash['message']) ?></span>
        <button type="button" class="alert-close" aria-label="Tutup">&times;</button>
      </div>
    <?php endif; ?>
    <?php
}

function renderLayoutFooter(): void
{
    ?>
  </div>
  <script src="<?= e(appUrl('assets/js/app.js')) ?>"></script>
</body>
</html>
    <?php
}
