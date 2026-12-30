<?php

namespace App\Models;

use CodeIgniter\Model;

/**
 * [DI LUAR MATERI] Model tabel `pesanan` untuk transaksi Pickup & Dine-in.
 */
class MPesanan extends Model
{
    protected $table = 'pesanan';
    protected $primaryKey = 'id';
    protected $allowedFields = [
        'kode_order',
        'member_id',
        'cara_menikmati',
        'nomor_meja',
        'promo_id',
        'kode_promo_dipakai',
        'metode_pembayaran',
        'id_transaksi_wallet',
        'subtotal',
        'potongan_diskon',
        'estimasi_cashback',
        'total_bayar',
        'status_pesanan',
        'status_pembayaran',
        'batas_bayar_at',
    ];
}
