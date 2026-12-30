<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * [DI LUAR MATERI] Model tabel `promo` (Diskon 20% & Voucher Cashback 30%).
 */
class MPromo extends Model
{
    protected $table = 'promo';
    protected $primaryKey = 'id';
    protected $allowedFields = [
        'kode_promo',
        'judul',
        'deskripsi',
        'tipe_promo',
        'nilai_persen',
        'maks_potongan',
        'min_belanja',
        'berlaku_sampai',
        'is_aktif',
    ];
}
