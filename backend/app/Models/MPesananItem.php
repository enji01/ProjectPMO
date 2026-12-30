<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * [DI LUAR MATERI] Model tabel `pesanan_item` untuk rincian item & kustomisasi.
 */
class MPesananItem extends Model
{
    protected $table = 'pesanan_item';
    protected $primaryKey = 'id';
    protected $allowedFields = [
        'pesanan_id',
        'produk_id',
        'nama_produk_snapshot',
        'harga_satuan',
        'sugar_level',
        'ice_level',
        'size',
        'tambahan_harga_size',
        'jumlah',
        'subtotal_item',
    ];
}
