<?php

namespace App\Controllers;

use App\Models\MFavorit;
use App\Models\MProduk;

/**
 * [DI LUAR MATERI] Controller resep favorit & kustomisasi tersimpan pelanggan.
 */
class FavoritController extends RestfulController
{
    public function list()
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $db = db_connect();
        $rows = $db->table('favorit f')
            ->select('f.id, f.member_id, f.produk_id, f.sugar_level, f.ice_level, f.size, p.nama_produk, p.deskripsi, p.harga, p.kategori, p.gambar, p.is_tersedia')
            ->join('produk p', 'p.id = f.produk_id')
            ->where('f.member_id', (int) $member['id'])
            ->orderBy('f.id', 'DESC')
            ->get()
            ->getResultArray();

        $formatted = array_map(static function (array $r): array {
            $tambahan = ($r['size'] === 'Large' && $r['kategori'] !== 'Snack') ? 5000 : 0;
            return [
                'id'           => (int) $r['id'],
                'produk_id'    => (int) $r['produk_id'],
                'nama_produk'  => $r['nama_produk'],
                'deskripsi'    => $r['deskripsi'],
                'kategori'     => $r['kategori'],
                'gambar'       => $r['gambar'],
                'harga_dasar'  => (int) $r['harga'],
                'harga_total'  => (int) $r['harga'] + $tambahan,
                'sugar_level'  => $r['sugar_level'],
                'ice_level'    => $r['ice_level'],
                'size'         => $r['size'],
                'is_tersedia'  => (int) $r['is_tersedia'] === 1,
            ];
        }, $rows);

        return $this->responseHasil(200, true, $formatted);
    }

    public function create()
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $produkId = (int) $this->request->getVar('produk_id');
        if (!(new MProduk())->find($produkId)) {
            return $this->responseHasil(404, false, 'Produk tidak ditemukan.');
        }

        $sugar = (string) ($this->request->getVar('sugar_level') ?: 'Normal');
        $ice   = (string) ($this->request->getVar('ice_level') ?: 'Normal Ice');
        $size  = (string) ($this->request->getVar('size') ?: 'Regular');

        $favModel = new MFavorit();
        $favModel->insert([
            'member_id'   => (int) $member['id'],
            'produk_id'   => $produkId,
            'sugar_level' => in_array($sugar, ['Normal', 'Less', 'No Sugar'], true) ? $sugar : 'Normal',
            'ice_level'   => in_array($ice, ['Normal Ice', 'Less Ice', 'No Ice'], true) ? $ice : 'Normal Ice',
            'size'        => in_array($size, ['Regular', 'Large'], true) ? $size : 'Regular',
        ]);

        $created = $favModel->find((int) $favModel->getInsertID());
        $created['id'] = (int) $created['id'];
        $created['produk_id'] = (int) $created['produk_id'];
        return $this->responseHasil(200, true, $created);
    }

    public function ubah($id)
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $favModel = new MFavorit();
        $existing = $favModel->find((int) $id);
        if (!$existing || (int) $existing['member_id'] !== (int) $member['id']) {
            return $this->responseHasil(404, false, 'Resep favorit tidak ditemukan.');
        }

        $input = $this->getInputArray();

        $sugar = trim((string) ($input['sugar_level'] ?? $existing['sugar_level']));
        $ice   = trim((string) ($input['ice_level'] ?? $existing['ice_level']));
        $size  = trim((string) ($input['size'] ?? $existing['size']));

        if (
            !in_array($sugar, ['Normal', 'Less', 'No Sugar', 'None'], true) ||
            !in_array($ice, ['Normal Ice', 'Less Ice', 'No Ice', 'None'], true) ||
            !in_array($size, ['Regular', 'Large', 'None'], true)
        ) {
            return $this->responseHasil(400, false, 'Pilihan kustomisasi favorit tidak valid.');
        }

        $favModel->update((int) $id, [
            'sugar_level' => $sugar,
            'ice_level'   => $ice,
            'size'        => $size,
        ]);

        return $this->responseHasil(200, true, $favModel->find((int) $id));
    }

    public function hapus($id)
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $favModel = new MFavorit();
        $existing = $favModel->find((int) $id);
        if (!$existing || (int) $existing['member_id'] !== (int) $member['id']) {
            return $this->responseHasil(404, false, 'Resep favorit tidak ditemukan.');
        }

        $favModel->delete((int) $id);
        return $this->responseHasil(200, true, true);
    }
}
