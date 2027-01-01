<?php

namespace App\Controllers;

use App\Models\MPesananItem;
use App\Models\MProduk;

/**
 * Controller katalog & manajemen menu produk (adaptasi Pertemuan 11 + filter kategori, search, & stok Barista).
 */
class ProdukController extends RestfulController
{
    public function list()
    {
        $model = new MProduk();

        $kategori = trim((string) $this->request->getGet('kategori'));
        $search   = trim((string) $this->request->getGet('search'));
        $isNew    = $this->request->getGet('is_new');
        $isPromo  = $this->request->getGet('is_promo');

        if ($kategori !== '' && $kategori !== 'Semua') {
            $model->where('kategori', $kategori);
        }
        if ($isNew === '1') {
            $model->where('is_new', 1);
        }
        if ($isPromo === '1') {
            $model->where('is_promo', 1);
        }
        if ($search !== '') {
            $model->groupStart()
                ->like('nama_produk', $search)
                ->orLike('deskripsi', $search)
                ->groupEnd();
        }

        $rows = $model->orderBy('id', 'ASC')->findAll();
        return $this->responseHasil(200, true, array_map([$this, 'formatProduk'], $rows));
    }

    public function detail($id)
    {
        $model = new MProduk();
        $row = $model->find((int) $id);
        if (!$row) {
            return $this->responseHasil(404, false, 'Produk tidak ditemukan.');
        }
        return $this->responseHasil(200, true, $this->formatProduk($row));
    }

    public function create()
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['owner'])) {
            return $this->responseHasil(403, false, 'Hanya Owner yang dapat menambah menu.');
        }

        $kode     = trim((string) $this->request->getVar('kode_produk'));
        $nama     = trim((string) $this->request->getVar('nama_produk'));
        $kategori = trim((string) ($this->request->getVar('kategori') ?: 'Coffee'));
        $desk     = trim((string) $this->request->getVar('deskripsi'));
        $harga    = (int) $this->request->getVar('harga');

        if ($kode === '' || $nama === '' || $harga <= 0) {
            return $this->responseHasil(400, false, 'Kode produk, nama menu, dan harga wajib diisi.');
        }

        $model = new MProduk();
        if ($model->where('kode_produk', $kode)->first()) {
            return $this->responseHasil(400, false, 'Kode produk sudah digunakan.');
        }

        $model->insert([
            'kode_produk' => $kode,
            'nama_produk' => $nama,
            'kategori'    => in_array($kategori, ['Coffee', 'Non Coffee', 'Snack'], true) ? $kategori : 'Coffee',
            'deskripsi'   => $desk !== '' ? $desk : 'Menu pilihan Laksana Coffee',
            'harga'       => $harga,
            'rating'      => (float) ($this->request->getVar('rating') ?: 4.8),
            'gambar'      => trim((string) ($this->request->getVar('gambar') ?: 'caramel_machiato.png')),
            'is_new'      => filter_var($this->request->getVar('is_new'), FILTER_VALIDATE_BOOLEAN) ? 1 : 0,
            'is_promo'    => filter_var($this->request->getVar('is_promo'), FILTER_VALIDATE_BOOLEAN) ? 1 : 0,
            'is_tersedia' => $this->request->getVar('is_tersedia') === null
                ? 1
                : (filter_var($this->request->getVar('is_tersedia'), FILTER_VALIDATE_BOOLEAN) ? 1 : 0),
        ]);

        $created = $model->find((int) $model->getInsertID());
        return $this->responseHasil(200, true, $this->formatProduk($created));
    }

    public function ubah($id)
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['owner'])) {
            return $this->responseHasil(403, false, 'Hanya Owner yang dapat mengubah menu.');
        }

        $model = new MProduk();
        $existing = $model->find((int) $id);
        if (!$existing) {
            return $this->responseHasil(404, false, 'Produk tidak ditemukan.');
        }

        $input = $this->getInputArray();

        $kode     = trim((string) ($input['kode_produk'] ?? $existing['kode_produk']));
        $nama     = trim((string) ($input['nama_produk'] ?? $existing['nama_produk']));
        $kategori = trim((string) ($input['kategori'] ?? $existing['kategori']));
        $desk     = trim((string) ($input['deskripsi'] ?? $existing['deskripsi']));
        $harga    = isset($input['harga']) ? (int) $input['harga'] : (int) $existing['harga'];
        $gambar   = trim((string) ($input['gambar'] ?? $existing['gambar']));

        if ($kode === '' || $nama === '' || $harga <= 0) {
            return $this->responseHasil(400, false, 'Kode produk, nama menu, dan harga (> 0) wajib diisi.');
        }
        if (!in_array($kategori, ['Coffee', 'Non Coffee', 'Snack'], true)) {
            return $this->responseHasil(400, false, 'Kategori harus Coffee, Non Coffee, atau Snack.');
        }
        if ($model->where('kode_produk', $kode)->where('id !=', (int) $id)->first()) {
            return $this->responseHasil(400, false, 'Kode produk sudah digunakan menu lain.');
        }

        $data = [
            'kode_produk' => $kode,
            'nama_produk' => $nama,
            'kategori'    => $kategori,
            'deskripsi'   => $desk !== '' ? $desk : $existing['deskripsi'],
            'harga'       => $harga,
            'gambar'      => $gambar !== '' ? $gambar : $existing['gambar'],
            'is_new'      => isset($input['is_new']) ? (filter_var($input['is_new'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0) : (int) $existing['is_new'],
            'is_promo'    => isset($input['is_promo']) ? (filter_var($input['is_promo'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0) : (int) $existing['is_promo'],
            'is_tersedia' => isset($input['is_tersedia']) ? (filter_var($input['is_tersedia'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0) : (int) $existing['is_tersedia'],
        ];

        $model->update((int) $id, $data);
        $updated = $model->find((int) $id);
        return $this->responseHasil(200, true, $this->formatProduk($updated));
    }

    public function hapus($id)
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['owner'])) {
            return $this->responseHasil(403, false, 'Hanya Owner yang dapat menghapus menu.');
        }

        $model = new MProduk();
        if (!$model->find((int) $id)) {
            return $this->responseHasil(404, false, 'Produk tidak ditemukan.');
        }

        // Jaga integritas ON DELETE RESTRICT tabel pesanan_item agar tidak melempar HTTP 500
        if ((new MPesananItem())->where('produk_id', (int) $id)->first()) {
            return $this->responseHasil(
                400,
                false,
                'Menu tidak dapat dihapus karena sudah tercatat dalam riwayat transaksi. Gunakan status Tersedia/Habis.'
            );
        }

        $model->delete((int) $id);
        return $this->responseHasil(200, true, true);
    }

    /**
     * [DI LUAR MATERI] Endpoint khusus Kasir/Barista & Owner untuk toggle cepat Tersedia/Habis.
     */
    public function ubahStok($id)
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['barista', 'owner'])) {
            return $this->responseHasil(403, false, 'Hanya Barista atau Owner yang dapat mengubah stok menu.');
        }

        $model = new MProduk();
        $existing = $model->find((int) $id);
        if (!$existing) {
            return $this->responseHasil(404, false, 'Produk tidak ditemukan.');
        }

        $input = $this->getInputArray();

        $isTersedia = isset($input['is_tersedia'])
            ? (filter_var($input['is_tersedia'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0)
            : ((int) $existing['is_tersedia'] === 1 ? 0 : 1);

        $model->update((int) $id, ['is_tersedia' => $isTersedia]);
        $updated = $model->find((int) $id);
        return $this->responseHasil(200, true, $this->formatProduk($updated));
    }

    private function formatProduk(array $row): array
    {
        return [
            'id'          => (int) $row['id'],
            'kode_produk' => $row['kode_produk'],
            'nama_produk' => $row['nama_produk'],
            'kategori'    => $row['kategori'],
            'deskripsi'   => $row['deskripsi'],
            'harga'       => (int) $row['harga'],
            'rating'      => (float) $row['rating'],
            'gambar'      => $row['gambar'],
            'is_new'      => (int) $row['is_new'] === 1,
            'is_promo'    => (int) $row['is_promo'] === 1,
            'is_tersedia' => (int) $row['is_tersedia'] === 1,
        ];
    }
}
