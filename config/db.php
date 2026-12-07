<?php
$host     = 'localhost';
$dbname   = 'rbfragrance';
$user     = 'postgres';
$password = 'password_postgres_anda';

$conn = pg_connect("host=$host dbname=$dbname user=$user password=$password");

if (!$conn) {
    die("Koneksi gagal: " . pg_last_error());
}

pg_query($conn, "SET search_path TO public");
pg_query($conn, "SET TIME ZONE 'Asia/Jakarta'");

function parsePgErrorMsg($raw)
{
    if (preg_match('/ERROR:\s*(.+?)(?:\r?\nCONTEXT:|$)/s', (string) $raw, $m)) {
        $msg = trim($m[1]);
        if (stripos($msg, 'unique') !== false || stripos($msg, 'duplicate key') !== false) {
            return 'Data duplikat terdeteksi (melanggar aturan UNIQUE database).';
        }
        if (stripos($msg, 'foreign key') !== false) {
            return 'Data tidak dapat dihapus karena masih dipakai oleh transaksi lain.';
        }
        if (stripos($msg, 'not-null') !== false || stripos($msg, 'null value') !== false) {
            return 'Ada kolom wajib yang belum diisi (NOT NULL).';
        }
        return $msg;
    }
    return $raw !== '' ? (string) $raw : 'Terjadi kesalahan pada database PostgreSQL.';
}
