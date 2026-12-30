<?php

use CodeIgniter\Router\RouteCollection;

/** @var RouteCollection $routes */
$routes->get('/', 'Home::index');

// 1. Autentikasi & Profil (Job 1)
$routes->post('/registrasi', 'RegistrasiController::registrasi');
$routes->post('/login', 'LoginController::login');
$routes->post('/logout', 'LoginController::logout');
$routes->get('/profil', 'ProfilController::show');
$routes->put('/profil', 'ProfilController::update');
$routes->post('/profil/update', 'ProfilController::update');

// 2. Katalog Produk Publik & CRUD Kompatibel Pertemuan 11 (Job 1 & Job 3)
$routes->group('produk', static function ($routes) {
    $routes->get('/', 'ProdukController::list');
    $routes->get('(:segment)', 'ProdukController::detail/$1');
    $routes->post('/', 'ProdukController::create');
    $routes->post('(:segment)/update', 'ProdukController::ubah/$1');
    $routes->put('(:segment)', 'ProdukController::ubah/$1');
    $routes->delete('(:segment)', 'ProdukController::hapus/$1');
});

// 3. Favorit, Promo, E-Wallet, & Transaksi Pelanggan (Job 2)
$routes->group('favorit', static function ($routes) {
    $routes->get('/', 'FavoritController::list');
    $routes->post('/', 'FavoritController::create');
    $routes->put('(:segment)', 'FavoritController::ubah/$1');
    $routes->post('(:segment)/update', 'FavoritController::ubah/$1');
    $routes->delete('(:segment)', 'FavoritController::hapus/$1');
});

$routes->get('/promo', 'PromoController::list');
$routes->post('/promo/cek', 'PromoController::cek');
$routes->get('/ewallet', 'EwalletController::list');

$routes->group('pesanan', static function ($routes) {
    $routes->get('/', 'PesananController::list');
    $routes->post('/', 'PesananController::create');
    $routes->get('(:segment)', 'PesananController::detail/$1');
    $routes->post('(:segment)/bayar', 'PesananController::bayar/$1');
    $routes->post('(:segment)/simulasi-status', 'PesananController::simulasiStatus/$1');
});

// 4. Ruang Kerja Kasir / Barista (Job 3)
$routes->group('barista', static function ($routes) {
    $routes->get('antrean', 'PesananController::antreanBarista');
    $routes->put('pesanan/(:segment)/status', 'PesananController::ubahStatusBarista/$1');
    $routes->post('pesanan/(:segment)/status', 'PesananController::ubahStatusBarista/$1');
    $routes->put('produk/(:segment)/stok', 'ProdukController::ubahStok/$1');
    $routes->post('produk/(:segment)/stok', 'ProdukController::ubahStok/$1');
});

// 5. Ruang Kerja Owner (Job 3)
$routes->group('owner', static function ($routes) {
    $routes->post('produk', 'ProdukController::create');
    $routes->put('produk/(:segment)', 'ProdukController::ubah/$1');
    $routes->post('produk/(:segment)/update', 'ProdukController::ubah/$1');
    $routes->delete('produk/(:segment)', 'ProdukController::hapus/$1');
    $routes->post('promo', 'PromoController::create');
    $routes->put('promo/(:segment)', 'PromoController::ubah/$1');
    $routes->post('promo/(:segment)/update', 'PromoController::ubah/$1');
    $routes->get('ringkasan', 'PesananController::ringkasanOwner');
});

// Preflight OPTIONS agar aman untuk Flutter Web / Emulator
$routes->options('(:any)', static function () {
    return response()->setStatusCode(200);
});
