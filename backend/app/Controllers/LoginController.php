<?php

namespace App\Controllers;

use App\Models\MMember;
use App\Models\MMemberToken;

/**
 * Controller autentikasi satu pintu (adaptasi Pertemuan 11 + dukungan role Pelanggan/Barista/Owner).
 */
class LoginController extends RestfulController
{
    public function login()
    {
        $email    = strtolower(trim((string) $this->request->getVar('email')));
        $password = (string) $this->request->getVar('password');

        if ($email === '' || $password === '') {
            return $this->responseHasil(400, false, 'Email dan kata sandi wajib diisi.');
        }

        $memberModel = new MMember();
        $member = $memberModel->where('email', $email)->first();
        if (!$member) {
            return $this->responseHasil(400, false, 'Email tidak ditemukan.');
        }

        if (!password_verify($password, $member['password'])) {
            return $this->responseHasil(400, false, 'Kata sandi tidak valid.');
        }

        $authKey = bin2hex(random_bytes(32));
        $tokenModel = new MMemberToken();
        $tokenModel->insert([
            'member_id' => (int) $member['id'],
            'auth_key'  => $authKey,
        ]);

        return $this->responseHasil(200, true, [
            'token' => $authKey,
            'user'  => [
                'id'            => (int) $member['id'],
                'nama'          => $member['nama'],
                'username'      => $member['username'],
                'bio'           => $member['bio'],
                'email'         => $member['email'],
                'no_hp'         => $member['no_hp'],
                'jenis_kelamin' => $member['jenis_kelamin'],
                'tanggal_lahir' => $member['tanggal_lahir'],
                'role'          => $member['role'],
                'notif_pesanan' => (int) $member['notif_pesanan'] === 1,
                'notif_promo'   => (int) $member['notif_promo'] === 1,
            ],
        ]);
    }

    public function logout()
    {
        $token = $this->getBearerToken();
        if ($token !== null) {
            $tokenModel = new MMemberToken();
            $tokenModel->where('auth_key', $token)->delete();
        }
        return $this->responseHasil(200, true, 'Logout berhasil');
    }
}
