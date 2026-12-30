<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model tabel `produk` (adaptasi Pertemuan 11 + kategori, rating, badge & stok).
 */
class MProduk extends Model
{
    protected $table = 'produk';
    protected $primaryKey = 'id';
    protected $allowedFields = [
        'kode_produk',
        'nama_produk',
        'kategori',
        'deskripsi',
        'harga',
        'rating',
        'gambar',
        'is_new',
        'is_promo',
        'is_tersedia',
    ];
}
