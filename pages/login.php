<?php
require_once __DIR__ . '/../config/auth.php';

if (isLoggedIn()) {
    redirectTo(defaultHomePath());
}

$error = '';
$emailVal = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!verifyCsrf()) {
        $error = 'Sesi formulir tidak valid. Silakan muat ulang halaman.';
    } else {
        $emailVal = trim((string) ($_POST['email'] ?? ''));
        $password = (string) ($_POST['password'] ?? '');
        $res = attemptLogin($emailVal, $password);

        if ($res['ok']) {
            redirectTo(defaultHomePath());
        }
        $error = $res['message'];
    }
}

$flash = getFlash();
?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Masuk — RbFragrance</title>
  <link rel="stylesheet" href="<?= e(appUrl('assets/css/style.css')) ?>">
</head>
<body>
  <div class="login-wrap">
    <div class="login-card">
      <div class="mb-12">
        <div class="brand">
          <span class="brand-mark">Rb</span>
          <span>RbFragrance</span>
        </div>
      </div>

      <h1 class="page-title" style="font-size: 22px; margin-top: 8px; margin-bottom: 16px;">Masuk</h1>

      <?php if ($flash): ?>
        <div class="alert alert-<?= e($flash['type']) ?>"><?= e($flash['message']) ?></div>
      <?php endif; ?>

      <?php if ($error !== ''): ?>
        <div class="alert alert-error"><?= e($error) ?></div>
      <?php endif; ?>

      <form method="post" action="">
        <?= csrfField() ?>

        <div class="form-group mb-12">
          <label class="form-label" for="email">Email Akun</label>
          <input class="form-control" type="email" id="email" name="email"
                 value="<?= e($emailVal) ?>" placeholder="nama@rbfragrance.id" required autofocus>
        </div>

        <div class="form-group mb-12">
          <label class="form-label" for="password">Password</label>
          <input class="form-control" type="password" id="password" name="password"
                 placeholder="••••••••" required>
        </div>

        <button type="submit" class="btn btn-dark" style="width: 100%; margin-top: 6px; padding: 12px;">
          Masuk ke Dashboard
        </button>
      </form>

      <div class="mt-18" style="padding-top: 16px; border-top: 1px solid var(--border-soft);">
        <div class="form-label">Akun Demo Cepat (Password: <code>password</code>)</div>
        <div class="demo-chips">
          <button type="button" class="demo-chip" onclick="fillDemo('pemilik@rbfragrance.id')">Anggito (Pemilik)</button>
          <button type="button" class="demo-chip" onclick="fillDemo('manajer@rbfragrance.id')">Jojo (Manajer)</button>
          <button type="button" class="demo-chip" onclick="fillDemo('supplier1@rbfragrance.id')">Abiyyu (Supplier)</button>
          <button type="button" class="demo-chip" onclick="fillDemo('marketing1@rbfragrance.id')">Arief (Marketing)</button>
        </div>
      </div>
    </div>
  </div>

  <script>
    function fillDemo(email) {
      document.getElementById('email').value = email;
      document.getElementById('password').value = 'password';
    }
  </script>
</body>
</html>
