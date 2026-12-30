<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * [DI LUAR MATERI] Model tabel `favorit` untuk menyimpan resep kustomisasi minuman.
 */
class MFavorit extends Model
{
    protected $table = 'favorit';
    protected $primaryKey = 'id';
    protected $allowedFields = [
        'member_id',
        'produk_id',
        'sugar_level',
        'ice_level',
        'size',
    ];
}
