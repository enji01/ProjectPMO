<?php

namespace App\Controllers;

use App\Models\MPromo;

/**
 * [DI LUAR MATERI] Controller manajemen dan validasi promo (Diskon 20% & Voucher Cashback 30%).
 */
class PromoController extends RestfulController
{
    public function list()
    {
        $model = new MPromo();
        $onlyActive = $this->request->getGet('aktif');
        if ($onlyActive === '1') {
            $model->where('is_aktif', 1);
        }
        $rows = $model->orderBy('id', 'ASC')->findAll();
        return $this->responseHasil(200, true, array_map([$this, 'formatPromo'], $rows));
    }

    public function cek()
    {
        $kode     = strtoupper(trim((string) $this->request->getVar('kode_promo')));
        $subtotal = (int) $this->request->getVar('subtotal');

        if ($kode === '') {
            return $this->responseHasil(400, false, 'Masukkan kode promo terlebih dahulu.');
        }

        $promo = (new MPromo())->where('kode_promo', $kode)->first();
        if (!$promo || (int) $promo['is_aktif'] !== 1) {
            return $this->responseHasil(404, false, 'Kode promo tidak ditemukan atau sudah tidak aktif.');
        }

        if ($promo['berlaku_sampai'] < date('Y-m-d')) {
            return $this->responseHasil(400, false, 'Masa berlaku promo sudah berakhir.');
        }

        $minBelanja = (int) $promo['min_belanja'];
        $potongan   = 0;
        $cashback   = 0;
        $memenuhi   = $subtotal >= $minBelanja;

        if ($memenuhi) {
            if ($promo['tipe_promo'] === 'diskon_persen') {
                $potongan = (int) round($subtotal * ((int) $promo['nilai_persen'] / 100));
                $maks = (int) $promo['maks_potongan'];
                if ($maks > 0 && $potongan > $maks) {
                    $potongan = $maks;
                }
            } else {
                $cashback = (int) round($subtotal * ((int) $promo['nilai_persen'] / 100));
                $maks = (int) $promo['maks_potongan'];
                if ($maks > 0 && $cashback > $maks) {
                    $cashback = $maks;
                }
            }
        }

        return $this->responseHasil(200, true, [
            'promo'             => $this->formatPromo($promo),
            'memenuhi_minimum'  => $memenuhi,
            'kurang_nominal'    => $memenuhi ? 0 : ($minBelanja - $subtotal),
            'potongan_diskon'   => $potongan,
            'estimasi_cashback' => $cashback,
            'total_bayar'       => max(0, $subtotal - $potongan),
        ]);
    }

    public function create()
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['owner'])) {
            return $this->responseHasil(403, false, 'Hanya Owner yang dapat menambah promo.');
        }

        $kode        = strtoupper(trim((string) $this->request->getVar('kode_promo')));
        $judul       = trim((string) $this->request->getVar('judul'));
        $nilaiPersen = (int) $this->request->getVar('nilai_persen');
        $berlaku     = trim((string) ($this->request->getVar('berlaku_sampai') ?: '2027-12-31'));

        if ($kode === '' || $judul === '') {
            return $this->responseHasil(400, false, 'Kode promo dan judul wajib diisi.');
        }
        if ($nilaiPersen < 1 || $nilaiPersen > 100) {
            return $this->responseHasil(400, false, 'Persentase promo harus di antara 1 sampai 100.');
        }
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $berlaku)) {
            return $this->responseHasil(400, false, 'Format tanggal berlaku harus YYYY-MM-DD.');
        }

        $model = new MPromo();
        if ($model->where('kode_promo', $kode)->first()) {
            return $this->responseHasil(400, false, 'Kode promo sudah terdaftar.');
        }

        $model->insert([
            'kode_promo'     => $kode,
            'judul'          => $judul,
            'deskripsi'      => trim((string) ($this->request->getVar('deskripsi') ?: $judul)),
            'tipe_promo'     => $this->request->getVar('tipe_promo') === 'cashback_persen' ? 'cashback_persen' : 'diskon_persen',
            'nilai_persen'   => $nilaiPersen,
            'maks_potongan'  => max(0, (int) $this->request->getVar('maks_potongan')),
            'min_belanja'    => max(0, (int) $this->request->getVar('min_belanja')),
            'berlaku_sampai' => $berlaku,
            'is_aktif'       => 1,
        ]);

        return $this->responseHasil(200, true, $this->formatPromo($model->find((int) $model->getInsertID())));
    }

    public function ubah($id)
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['owner'])) {
            return $this->responseHasil(403, false, 'Hanya Owner yang dapat mengubah promo.');
        }

        $model = new MPromo();
        $existing = $model->find((int) $id);
        if (!$existing) {
            return $this->responseHasil(404, false, 'Promo tidak ditemukan.');
        }

        $input = $this->getInputArray();

        $kode        = strtoupper(trim((string) ($input['kode_promo'] ?? $existing['kode_promo'])));
        $judul       = trim((string) ($input['judul'] ?? $existing['judul']));
        $deskripsi   = trim((string) ($input['deskripsi'] ?? $existing['deskripsi']));
        $tipePromo   = trim((string) ($input['tipe_promo'] ?? $existing['tipe_promo']));
        $nilaiPersen = isset($input['nilai_persen']) ? (int) $input['nilai_persen'] : (int) $existing['nilai_persen'];
        $maksPot     = isset($input['maks_potongan']) ? max(0, (int) $input['maks_potongan']) : (int) $existing['maks_potongan'];
        $minBelanja  = isset($input['min_belanja']) ? max(0, (int) $input['min_belanja']) : (int) $existing['min_belanja'];
        $berlaku     = trim((string) ($input['berlaku_sampai'] ?? $existing['berlaku_sampai']));

        if ($kode === '' || $judul === '') {
            return $this->responseHasil(400, false, 'Kode promo dan judul tidak boleh kosong.');
        }
        if (!in_array($tipePromo, ['diskon_persen', 'cashback_persen'], true)) {
            return $this->responseHasil(400, false, 'Tipe promo tidak valid.');
        }
        if ($nilaiPersen < 1 || $nilaiPersen > 100) {
            return $this->responseHasil(400, false, 'Persentase promo harus di antara 1 sampai 100.');
        }
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $berlaku)) {
            return $this->responseHasil(400, false, 'Format tanggal berlaku harus YYYY-MM-DD.');
        }
        if ($model->where('kode_promo', $kode)->where('id !=', (int) $id)->first()) {
            return $this->responseHasil(400, false, 'Kode promo sudah digunakan promo lain.');
        }

        $model->update((int) $id, [
            'kode_promo'     => $kode,
            'judul'          => $judul,
            'deskripsi'      => $deskripsi !== '' ? $deskripsi : $judul,
            'tipe_promo'     => $tipePromo,
            'nilai_persen'   => $nilaiPersen,
            'maks_potongan'  => $maksPot,
            'min_belanja'    => $minBelanja,
            'berlaku_sampai' => $berlaku,
            'is_aktif'       => isset($input['is_aktif']) ? (filter_var($input['is_aktif'], FILTER_VALIDATE_BOOLEAN) ? 1 : 0) : (int) $existing['is_aktif'],
        ]);

        return $this->responseHasil(200, true, $this->formatPromo($model->find((int) $id)));
    }

    private function formatPromo(array $row): array
    {
        return [
            'id'             => (int) $row['id'],
            'kode_promo'     => $row['kode_promo'],
            'judul'          => $row['judul'],
            'deskripsi'      => $row['deskripsi'],
            'tipe_promo'     => $row['tipe_promo'],
            'nilai_persen'   => (int) $row['nilai_persen'],
            'maks_potongan'  => (int) $row['maks_potongan'],
            'min_belanja'    => (int) $row['min_belanja'],
            'berlaku_sampai' => $row['berlaku_sampai'],
            'is_aktif'       => (int) $row['is_aktif'] === 1,
        ];
    }
}
