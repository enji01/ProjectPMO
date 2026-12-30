<?php

namespace App\Controllers;

use App\Models\MEwalletSaldo;

/**
 * [DI LUAR MATERI] Controller pembaca saldo 5 E-Wallet simulasi milik pelanggan.
 */
class EwalletController extends RestfulController
{
    public function list()
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $rows = (new MEwalletSaldo())
            ->where('member_id', (int) $member['id'])
            ->orderBy('id', 'ASC')
            ->findAll();

        $formatted = array_map(static function (array $r): array {
            return [
                'id'          => (int) $r['id'],
                'kode_wallet' => $r['kode_wallet'],
                'nama_wallet' => $r['nama_wallet'],
                'saldo'       => (int) $r['saldo'],
                'warna_hex'   => $r['warna_hex'],
            ];
        }, $rows);

        return $this->responseHasil(200, true, $formatted);
    }
}
