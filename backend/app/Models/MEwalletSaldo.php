<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * [DI LUAR MATERI] Model tabel `ewallet_saldo` untuk simulasi 5 saldo dompet digital.
 */
class MEwalletSaldo extends Model
{
    protected $table = 'ewallet_saldo';
    protected $primaryKey = 'id';
    protected $allowedFields = [
        'member_id',
        'kode_wallet',
        'nama_wallet',
        'saldo',
        'warna_hex',
    ];
}
