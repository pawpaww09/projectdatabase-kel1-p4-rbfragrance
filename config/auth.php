<?php
require_once __DIR__ . '/db.php';

define('ROLE_PEMILIK',   'Pemilik');
define('ROLE_MANAJER',   'Manajer');
define('ROLE_SUPPLIER',  'Supplier');
define('ROLE_MARKETING', 'Marketing');

function startAppSession()
{
    if (session_status() === PHP_SESSION_NONE) {
        session_start();
    }
}

startAppSession();

function appBasePath()
{
    $scriptName = str_replace('\\', '/', $_SERVER['SCRIPT_NAME'] ?? '');
    if (preg_match('#^(.*?)/pages/[^/]+$#', $scriptName, $matches)) {
        return $matches[1];
    }
    $dir = rtrim(str_replace('\\', '/', dirname($scriptName)), '/');
    return ($dir === '.' || $dir === '') ? '' : $dir;
}

function appUrl($path = '')
{
    $base = appBasePath();
    $cleanPath = ltrim($path, '/');
    return ($base !== '' ? $base : '') . '/' . $cleanPath;
}

function redirectTo($path)
{
    header('Location: ' . appUrl($path));
    exit;
}

function hashPassword($plainPassword)
{
    return password_hash($plainPassword, PASSWORD_BCRYPT);
}

function attemptLogin($email, $password)
{
    global $conn;

    $email = trim($email);
    if ($email === '' || $password === '') {
        return ['ok' => false, 'message' => 'Email dan password wajib diisi.'];
    }

    $resPemilik = pg_query_params(
        $conn,
        'SELECT id_pemilik, nama_pemilik, email, password_hash FROM pemilik_usaha WHERE LOWER(email) = LOWER($1) LIMIT 1',
        array($email)
    );
    $pemilik = $resPemilik ? pg_fetch_assoc($resPemilik) : false;

    if ($pemilik && password_verify($password, $pemilik['password_hash'])) {
        session_regenerate_id(true);
        $_SESSION['user_id']    = (int) $pemilik['id_pemilik'];
        $_SESSION['user_type']  = 'pemilik';
        $_SESSION['nama']       = $pemilik['nama_pemilik'];
        $_SESSION['email']      = $pemilik['email'];
        $_SESSION['role']       = ROLE_PEMILIK;
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));

        return ['ok' => true, 'message' => 'Selamat datang kembali, ' . $pemilik['nama_pemilik'] . '.'];
    }

    $resStaff = pg_query_params(
        $conn,
        'SELECT id_staff, nama_staff, email, password_hash, jabatan, id_manager FROM staff WHERE LOWER(email) = LOWER($1) LIMIT 1',
        array($email)
    );
    $staff = $resStaff ? pg_fetch_assoc($resStaff) : false;

    if ($staff && password_verify($password, $staff['password_hash'])) {
        session_regenerate_id(true);
        $_SESSION['user_id']    = (int) $staff['id_staff'];
        $_SESSION['user_type']  = 'staff';
        $_SESSION['nama']       = $staff['nama_staff'];
        $_SESSION['email']      = $staff['email'];
        $_SESSION['role']       = $staff['jabatan'];
        $_SESSION['id_manager'] = $staff['id_manager'] !== null ? (int) $staff['id_manager'] : null;
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));

        return ['ok' => true, 'message' => 'Selamat datang kembali, ' . $staff['nama_staff'] . '.'];
    }

    return ['ok' => false, 'message' => 'Email atau password tidak sesuai.'];
}

function logoutUser()
{
    $_SESSION = [];
    session_destroy();
}

function isLoggedIn()
{
    return isset($_SESSION['user_id'], $_SESSION['role'], $_SESSION['user_type']);
}

function currentRole()
{
    return isLoggedIn() ? (string) $_SESSION['role'] : null;
}

function currentUser()
{
    if (!isLoggedIn()) return null;
    return [
        'id'         => (int) $_SESSION['user_id'],
        'type'       => (string) $_SESSION['user_type'],
        'nama'       => (string) ($_SESSION['nama'] ?? ''),
        'email'      => (string) ($_SESSION['email'] ?? ''),
        'role'       => (string) $_SESSION['role'],
        'id_manager' => $_SESSION['id_manager'] ?? null,
    ];
}

function currentStaffId()
{
    if (!isLoggedIn() || $_SESSION['user_type'] !== 'staff') return null;
    return (int) $_SESSION['user_id'];
}

function hasRole($roles)
{
    $role = currentRole();
    if ($role === null) return false;
    $allowed = is_array($roles) ? $roles : [$roles];
    return in_array($role, $allowed, true);
}

function requireLogin()
{
    if (!isLoggedIn()) {
        setFlash('warning', 'Silakan login terlebih dahulu.');
        redirectTo('pages/login.php');
    }
}

function defaultHomePath()
{
    $role = currentRole();
    if ($role === ROLE_SUPPLIER) return 'pages/supply.php';
    if ($role === ROLE_MARKETING) return 'pages/pesanan.php';
    return 'pages/dashboard.php';
}

function requireRole($allowedRoles)
{
    requireLogin();
    if (!hasRole($allowedRoles)) {
        setFlash('error', 'Akses ditolak untuk peran ' . currentRole() . '.');
        redirectTo(defaultHomePath());
    }
}

function canViewDashboard()       { return hasRole([ROLE_PEMILIK, ROLE_MANAJER]); }
function canViewSupply()          { return hasRole([ROLE_PEMILIK, ROLE_MANAJER, ROLE_SUPPLIER, ROLE_MARKETING]); }
function canEditSupply()          { return hasRole([ROLE_MANAJER, ROLE_SUPPLIER]); }
function canManageOrders()        { return hasRole([ROLE_PEMILIK, ROLE_MANAJER, ROLE_MARKETING]); }
function canEditOrders()          { return hasRole([ROLE_MANAJER, ROLE_MARKETING]); }
function canManageCustomers()     { return hasRole([ROLE_PEMILIK, ROLE_MANAJER, ROLE_MARKETING]); }
function canEditCustomers()       { return hasRole([ROLE_MANAJER, ROLE_MARKETING]); }
function canManageStaffAndStores(){ return hasRole([ROLE_PEMILIK, ROLE_MANAJER]); }
function isPemilik()              { return hasRole(ROLE_PEMILIK); }

function csrfToken()
{
    if (empty($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }
    return (string) $_SESSION['csrf_token'];
}

function csrfField()
{
    return '<input type="hidden" name="csrf_token" value="' . e(csrfToken()) . '">';
}

function verifyCsrf($token = null)
{
    $submitted = $token ?? (string) ($_POST['csrf_token'] ?? '');
    $expected  = (string) ($_SESSION['csrf_token'] ?? '');
    return $submitted !== '' && $expected !== '' && hash_equals($expected, $submitted);
}

function requireValidCsrf($fallbackPath = 'pages/dashboard.php')
{
    if (!verifyCsrf()) {
        setFlash('error', 'Sesi formulir tidak valid. Silakan coba lagi.');
        redirectTo($fallbackPath);
    }
}

function setFlash($type, $message)
{
    $_SESSION['flash'] = ['type' => $type, 'message' => $message];
}

function getFlash()
{
    if (!isset($_SESSION['flash'])) return null;
    $flash = $_SESSION['flash'];
    unset($_SESSION['flash']);
    return $flash;
}

function e($value)
{
    return htmlspecialchars((string) $value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function formatRupiah($nominal)
{
    $angka = (float) ($nominal ?? 0);
    return ($angka < 0 ? '-Rp ' : 'Rp ') . number_format(abs($angka), 0, ',', '.');
}

function formatTanggal($tanggal, $withTime = false)
{
    if ($tanggal === null || trim((string) $tanggal) === '') return '-';
    try {
        return (new DateTime($tanggal))->format($withTime ? 'd M Y, H:i' : 'd M Y');
    } catch (Exception $e) {
        return (string) $tanggal;
    }
}
