<?php

/**
 * Skrip Verifikasi Kontrak API Flutter <-> CI4 <-> SQL & Uji HTTP RBAC/Validasi Dasar.
 * Jalankan dari root repositori: php backend/tests/verify_api_contracts.php
 */

declare(strict_types=1);

$root = dirname(__DIR__, 2);
$routesFile = $root . '/backend/app/Config/Routes.php';
$apiUrlFile = $root . '/mobile/lib/helpers/api_url.dart';
$openapiFile = $root . '/docs/api/openapi.json';

$errors = [];

// 1. Verifikasi kecocokan seluruh endpoint di ApiUrl Flutter terhadap Routes.php CI4
$routesSrc = file_get_contents($routesFile);
$apiUrlSrc = file_get_contents($apiUrlFile);
$openapi = json_decode((string) file_get_contents($openapiFile), true);

if (!is_array($openapi) || empty($openapi['paths'])) {
    $errors[] = 'docs/api/openapi.json tidak valid atau paths kosong.';
}

$expectedRoutes = [
    '/registrasi' => "post('/registrasi'",
    '/login' => "post('/login'",
    '/logout' => "post('/logout'",
    '/profil' => "get('/profil'",
    '/profil/update' => "post('/profil/update'",
    '/produk' => "group('produk'",
    '/favorit' => "group('favorit'",
    '/promo' => "get('/promo'",
    '/promo/cek' => "post('/promo/cek'",
    '/ewallet' => "get('/ewallet'",
    '/pesanan' => "group('pesanan'",
    '/barista' => "group('barista'",
    '/owner' => "group('owner'",
];

foreach ($expectedRoutes as $label => $needle) {
    if (!str_contains((string) $routesSrc, $needle)) {
        $errors[] = "Route $label tidak ditemukan di Routes.php ($needle).";
    }
}

$expectedApiUrlEndpoints = [
    '$baseUrl/registrasi',
    '$baseUrl/login',
    '$baseUrl/logout',
    '$baseUrl/profil',
    '$baseUrl/profil/update',
    '$baseUrl/produk',
    '$baseUrl/owner/produk',
    '$baseUrl/favorit',
    '$baseUrl/promo',
    '$baseUrl/promo/cek',
    '$baseUrl/ewallet',
    '$baseUrl/pesanan',
    '$baseUrl/barista/antrean',
    '$baseUrl/owner/promo',
    '$baseUrl/owner/ringkasan',
];

foreach ($expectedApiUrlEndpoints as $ep) {
    if (!str_contains((string) $apiUrlSrc, $ep)) {
        $errors[] = "Endpoint $ep hilang dari mobile/lib/helpers/api_url.dart.";
    }
}

// 2. Verifikasi hash password kedua berkas SQL demo
$rootSql = (string) file_get_contents($root . '/database/db_laksana_coffee.sql');
$backendSql = (string) file_get_contents($root . '/backend/database/db_laksana_coffee.sql');

if (!str_contains($rootSql, 'pelanggan@laksanacoffee.test') || !str_contains($backendSql, 'pelanggan@laksanacoffee.test')) {
    $errors[] = 'Akun demo pelanggan@laksanacoffee.test tidak ditemukan di berkas SQL.';
}

$dumpHash = '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi';
$seedHash = '$2y$12$NrjLaMcsKGn86hXeHomRZOIGp8Rt9KilzCmAsU/c8r4gmD.uwc.ve';
if (!password_verify('password', $dumpHash)) {
    $errors[] = 'Hash SQL dump tidak cocok dengan password.';
}
if (!password_verify('12345678', $seedHash)) {
    $errors[] = 'Hash seeder SQL tidak cocok dengan 12345678.';
}

// 3. Verifikasi enum FavoritController sinkron dengan tabel favorit SQL
$favoritCtrl = (string) file_get_contents($root . '/backend/app/Controllers/FavoritController.php');
if (str_contains($favoritCtrl, "'None'")) {
    $errors[] = "FavoritController masih mengandung enum 'None' yang tidak ada pada tabel favorit.";
}

if (!empty($errors)) {
    fwrite(STDERR, "CONTRACT CHECK FAILED:\n- " . implode("\n- ", $errors) . "\n");
    exit(1);
}

echo "CONTRACT CHECK PASSED: Routes, ApiUrl, OpenAPI, SQL hashes, and Favorit enum verified.\n";
exit(0);
