<?php

namespace App\Controllers;

use App\Models\MMember;

/**
 * [DI LUAR MATERI] Controller profil akun & pengaturan notifikasi pengguna (persisten MySQL).
 */
class ProfilController extends RestfulController
{
    public function show()
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        return $this->responseHasil(200, true, [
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
        ]);
    }

    public function update()
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $input = $this->getInputArray();

        $updateData = [];
        $allowedTextFields = ['nama', 'username', 'bio', 'no_hp', 'jenis_kelamin', 'tanggal_lahir'];
        foreach ($allowedTextFields as $field) {
            if (array_key_exists($field, $input)) {
                $val = trim((string) $input[$field]);
                if ($field === 'nama' && $val === '') {
                    return $this->responseHasil(400, false, 'Nama tidak boleh kosong.');
                }
                if ($field === 'no_hp' && $val === '') {
                    return $this->responseHasil(400, false, 'Nomor HP tidak boleh kosong.');
                }
                if ($field === 'tanggal_lahir' && $val !== '') {
                    $dt = \DateTime::createFromFormat('Y-m-d', $val);
                    if (!$dt || $dt->format('Y-m-d') !== $val) {
                        return $this->responseHasil(400, false, 'Format tanggal lahir harus YYYY-MM-DD.');
                    }
                }
                $updateData[$field] = $val !== '' ? $val : null;
            }
        }

        if (array_key_exists('notif_pesanan', $input)) {
            $updateData['notif_pesanan'] = filter_var($input['notif_pesanan'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
        }
        if (array_key_exists('notif_promo', $input)) {
            $updateData['notif_promo'] = filter_var($input['notif_promo'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
        }

        if (!empty($updateData)) {
            $memberModel = new MMember();
            $memberModel->update((int) $member['id'], $updateData);
        }

        $fresh = (new MMember())->find((int) $member['id']);
        unset($fresh['password']);
        $fresh['id']            = (int) $fresh['id'];
        $fresh['notif_pesanan'] = (int) $fresh['notif_pesanan'] === 1;
        $fresh['notif_promo']   = (int) $fresh['notif_promo'] === 1;

        return $this->responseHasil(200, true, $fresh);
    }
}
