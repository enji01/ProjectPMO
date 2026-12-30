<?php

namespace App\Controllers;

use App\Models\MEwalletSaldo;
use App\Models\MMember;

/**
 * Controller pendaftaran akun pelanggan baru (adaptasi Pertemuan 11 + seed 5 E-Wallet).
 */
class RegistrasiController extends RestfulController
{
    public function registrasi()
    {
        $nama     = trim((string) $this->request->getVar('nama'));
        $email    = strtolower(trim((string) $this->request->getVar('email')));
        $noHp     = trim((string) $this->request->getVar('no_hp'));
        $password = (string) $this->request->getVar('password');

        if ($nama === '' || $email === '' || $password === '') {
            return $this->responseHasil(400, false, 'Nama, email, dan kata sandi wajib diisi.');
        }

        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            return $this->responseHasil(400, false, 'Format email tidak valid.');
        }

        if (strlen($password) < 6) {
            return $this->responseHasil(400, false, 'Kata sandi minimal 6 karakter.');
        }

        $memberModel = new MMember();
        if ($memberModel->where('email', $email)->first()) {
            return $this->responseHasil(400, false, 'Email sudah terdaftar. Silakan masuk.');
        }

        $memberModel->insert([
            'nama'     => $nama,
            'username' => strtolower(preg_replace('/[^a-zA-Z0-9]/', '', $nama)),
            'email'    => $email,
            'no_hp'    => $noHp !== '' ? $noHp : '0812 3456 7890',
            'password' => password_hash($password, PASSWORD_BCRYPT),
            'role'     => 'pelanggan',
        ]);

        $newMemberId = (int) $memberModel->getInsertID();

        // [DI LUAR MATERI] Otomatis siapkan 5 saldo E-Wallet simulasi untuk akun baru
        $walletModel = new MEwalletSaldo();
        $defaultWallets = [
            ['OVO', 'OVO', 223000, '#4B2D83'],
            ['GoPay', 'GoPay / GoPay Later', 150000, '#00AED6'],
            ['ShopeePay', 'ShopeePay', 0, '#EE4D2D'],
            ['DANA', 'DANA', 30000, '#118EEA'],
            ['Jenius Pay', 'Jenius Pay', 0, '#2B6CB0'],
        ];
        foreach ($defaultWallets as $w) {
            $walletModel->insert([
                'member_id'   => $newMemberId,
                'kode_wallet' => $w[0],
                'nama_wallet' => $w[1],
                'saldo'       => $w[2],
                'warna_hex'   => $w[3],
            ]);
        }

        return $this->responseHasil(200, true, 'Registrasi berhasil');
    }
}
