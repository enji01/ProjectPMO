<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * Model tabel `member_token` untuk menyimpan auth_key sesi login.
 */
class MMemberToken extends Model
{
    protected $table = 'member_token';
    protected $primaryKey = 'id';
    protected $allowedFields = ['member_id', 'auth_key'];
}
