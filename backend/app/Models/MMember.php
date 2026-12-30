<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model tabel `member` (adaptasi Pertemuan 11 + tambahan kolom role & profil).
 */
class MMember extends Model
{
    protected $table = 'member';
    protected $primaryKey = 'id';
    protected $allowedFields = [
        'nama',
        'username',
        'bio',
        'email',
        'no_hp',
        'jenis_kelamin',
        'tanggal_lahir',
        'password',
        'role',
        'notif_pesanan',
        'notif_promo',
    ];
}
