<?php

namespace App\Controllers;

use App\Models\MEwalletSaldo;
use App\Models\MPesanan;
use App\Models\MPesananItem;
use App\Models\MProduk;
use App\Models\MPromo;

/**
 * [DI LUAR MATERI] Controller transaksi pesanan, pembayaran E-Wallet,
 * status 5 tahap (Barista + Timer Demo), dan ringkasan omzet Owner.
 */
class PesananController extends RestfulController
{
    private const TAHAP_STATUS = [
        'Pesanan diterima',
        'Pesanan dikonfirmasi',
        'Sedang dibuat',
        'Siap diambil',
        'Selesai',
    ];

    public function create()
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $input = $this->request->getJSON(true);
        if (!is_array($input)) {
            return $this->responseHasil(400, false, 'Payload JSON tidak valid.');
        }

        $caraMenikmati = ($input['cara_menikmati'] ?? 'Pickup') === 'Dine-in' ? 'Dine-in' : 'Pickup';
        $nomorMeja     = isset($input['nomor_meja']) ? trim((string) $input['nomor_meja']) : '';
        $metodeBayar   = trim((string) ($input['metode_pembayaran'] ?? 'OVO'));
        $kodePromo     = strtoupper(trim((string) ($input['kode_promo'] ?? '')));
        $itemsInput    = $input['items'] ?? [];

        if ($caraMenikmati === 'Dine-in' && $nomorMeja === '') {
            return $this->responseHasil(400, false, 'Nomor meja wajib diisi untuk mode Dine-in.');
        }

        if (!is_array($itemsInput) || empty($itemsInput)) {
            return $this->responseHasil(400, false, 'Keranjang belanja masih kosong.');
        }

        $produkModel = new MProduk();
        $subtotal    = 0;
        $preparedItems = [];

        foreach ($itemsInput as $item) {
            $produkId = (int) ($item['produk_id'] ?? 0);
            $jumlah   = max(1, (int) ($item['jumlah'] ?? 1));
            $produk   = $produkModel->find($produkId);

            if (!$produk) {
                return $this->responseHasil(404, false, "Menu dengan ID $produkId tidak ditemukan.");
            }
            if ((int) $produk['is_tersedia'] !== 1) {
                return $this->responseHasil(400, false, "Menu {$produk['nama_produk']} sedang habis.");
            }

            $isSnack = $produk['kategori'] === 'Snack';
            $sugar   = $isSnack ? 'None' : trim((string) ($item['sugar_level'] ?? 'Normal'));
            $ice     = $isSnack ? 'None' : trim((string) ($item['ice_level'] ?? 'Normal Ice'));
            $size    = $isSnack ? 'None' : trim((string) ($item['size'] ?? 'Regular'));
            if (
                !$isSnack && (
                    !in_array($sugar, ['Normal', 'Less', 'No Sugar'], true) ||
                    !in_array($ice, ['Normal Ice', 'Less Ice', 'No Ice'], true) ||
                    !in_array($size, ['Regular', 'Large'], true)
                )
            ) {
                return $this->responseHasil(400, false, 'Pilihan kustomisasi minuman tidak valid.');
            }
            $extra   = (!$isSnack && $size === 'Large') ? 5000 : 0;

            $hargaDasar   = (int) $produk['harga'];
            $subtotalItem = ($hargaDasar + $extra) * $jumlah;
            $subtotal    += $subtotalItem;

            $preparedItems[] = [
                'produk_id'            => $produkId,
                'nama_produk_snapshot' => $produk['nama_produk'],
                'harga_satuan'         => $hargaDasar,
                'sugar_level'          => $sugar,
                'ice_level'            => $ice,
                'size'                 => $size,
                'tambahan_harga_size'  => $extra,
                'jumlah'               => $jumlah,
                'subtotal_item'        => $subtotalItem,
            ];
        }

        // Validasi maksimal 1 promo (RULE-05 non-stackable)
        $promoId         = null;
        $kodeDipakai     = null;
        $potonganDiskon  = 0;
        $estimasiCashback = 0;

        if ($kodePromo !== '') {
            $promo = (new MPromo())->where('kode_promo', $kodePromo)->first();
            if ($promo && (int) $promo['is_aktif'] === 1 && $promo['berlaku_sampai'] >= date('Y-m-d')) {
                $minBelanja = (int) $promo['min_belanja'];
                if ($subtotal >= $minBelanja) {
                    $promoId     = (int) $promo['id'];
                    $kodeDipakai = $promo['kode_promo'];
                    if ($promo['tipe_promo'] === 'diskon_persen') {
                        $potonganDiskon = (int) round($subtotal * ((int) $promo['nilai_persen'] / 100));
                        $maks = (int) $promo['maks_potongan'];
                        if ($maks > 0 && $potonganDiskon > $maks) {
                            $potonganDiskon = $maks;
                        }
                    } else {
                        $estimasiCashback = (int) round($subtotal * ((int) $promo['nilai_persen'] / 100));
                        $maks = (int) $promo['maks_potongan'];
                        if ($maks > 0 && $estimasiCashback > $maks) {
                            $estimasiCashback = $maks;
                        }
                    }
                }
            }
        }

        $totalBayar = max(0, $subtotal - $potonganDiskon);

        $pesananModel = new MPesanan();
        $lastRow = $pesananModel->orderBy('id', 'DESC')->first();
        $nextNum = $lastRow ? (124 + (int) $lastRow['id']) : 124;
        $kodeOrder = '#A' . str_pad((string) $nextNum, 4, '0', STR_PAD_LEFT);

        $pesananModel->insert([
            'kode_order'          => $kodeOrder,
            'member_id'           => (int) $member['id'],
            'cara_menikmati'      => $caraMenikmati,
            'nomor_meja'          => $caraMenikmati === 'Dine-in' ? $nomorMeja : null,
            'promo_id'            => $promoId,
            'kode_promo_dipakai'  => $kodeDipakai,
            'metode_pembayaran'   => $metodeBayar,
            'subtotal'            => $subtotal,
            'potongan_diskon'     => $potonganDiskon,
            'estimasi_cashback'   => $estimasiCashback,
            'total_bayar'         => $totalBayar,
            'status_pesanan'      => 'Pesanan diterima',
            'status_pembayaran'   => 'Menunggu',
            'batas_bayar_at'      => date('Y-m-d H:i:s', strtotime('+10 minutes')),
        ]);

        $pesananId = (int) $pesananModel->getInsertID();
        $itemModel = new MPesananItem();
        foreach ($preparedItems as $pItem) {
            $pItem['pesanan_id'] = $pesananId;
            $itemModel->insert($pItem);
        }

        return $this->responseHasil(200, true, $this->buildOrderDetail($pesananId));
    }

    public function bayar($id)
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $pesananModel = new MPesanan();
        $pesanan = $pesananModel->find((int) $id);
        if (!$pesanan || (int) $pesanan['member_id'] !== (int) $member['id']) {
            return $this->responseHasil(404, false, 'Pesanan tidak ditemukan.');
        }

        if ($pesanan['status_pembayaran'] === 'Lunas') {
            return $this->responseHasil(200, true, $this->buildOrderDetail((int) $id));
        }

        $input = $this->getInputArray();
        $metode = trim((string) ($input['metode_pembayaran'] ?? $pesanan['metode_pembayaran']));

        // Cek & potong saldo E-Wallet simulasi (RULE-06)
        $walletModel = new MEwalletSaldo();
        $wallet = $walletModel
            ->where('member_id', (int) $member['id'])
            ->where('kode_wallet', $metode)
            ->first();

        if (!$wallet) {
            return $this->responseHasil(400, false, "Dompet digital $metode tidak tersedia.");
        }

        $totalBayar = (int) $pesanan['total_bayar'];
        if ((int) $wallet['saldo'] < $totalBayar) {
            return $this->responseHasil(
                400,
                false,
                "Saldo {$wallet['nama_wallet']} tidak mencukupi (Rp" . number_format((int) $wallet['saldo'], 0, ',', '.') . ")."
            );
        }

        $walletModel->update((int) $wallet['id'], [
            'saldo' => (int) $wallet['saldo'] - $totalBayar,
        ]);

        $trxId = strtoupper(str_replace(' ', '', $metode)) . '-' . date('YmdHis') . '-' . $id;
        $pesananModel->update((int) $id, [
            'metode_pembayaran'   => $metode,
            'id_transaksi_wallet' => $trxId,
            'status_pembayaran'   => 'Lunas',
        ]);

        return $this->responseHasil(200, true, $this->buildOrderDetail((int) $id));
    }

    public function list()
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $rows = (new MPesanan())
            ->where('member_id', (int) $member['id'])
            ->orderBy('id', 'DESC')
            ->findAll();

        $result = array_map(fn(array $r) => $this->buildOrderDetail((int) $r['id']), $rows);
        return $this->responseHasil(200, true, $result);
    }

    public function detail($id)
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $pesanan = (new MPesanan())->find((int) $id);
        if (!$pesanan) {
            return $this->responseHasil(404, false, 'Pesanan tidak ditemukan.');
        }

        if ($member['role'] === 'pelanggan' && (int) $pesanan['member_id'] !== (int) $member['id']) {
            return $this->responseHasil(403, false, 'Anda tidak berhak melihat pesanan ini.');
        }

        return $this->responseHasil(200, true, $this->buildOrderDetail((int) $id));
    }

    /**
     * Memajukan status pesanan 1 tahap untuk mode Timer Demo 5 detik/tahap (OQ-03).
     */
    public function simulasiStatus($id)
    {
        $member = $this->getAuthenticatedMember();
        if ($member === null) {
            return $this->responseHasil(401, false, 'Silakan login terlebih dahulu.');
        }

        $pesananModel = new MPesanan();
        $pesanan = $pesananModel->find((int) $id);
        if (!$pesanan) {
            return $this->responseHasil(404, false, 'Pesanan tidak ditemukan.');
        }

        if ($member['role'] === 'pelanggan' && (int) $pesanan['member_id'] !== (int) $member['id']) {
            return $this->responseHasil(403, false, 'Akses ditolak.');
        }

        $idx = array_search($pesanan['status_pesanan'], self::TAHAP_STATUS, true);
        if ($idx !== false && $idx < count(self::TAHAP_STATUS) - 1) {
            $nextStatus = self::TAHAP_STATUS[$idx + 1];
            $pesananModel->update((int) $id, ['status_pesanan' => $nextStatus]);
        }

        return $this->responseHasil(200, true, $this->buildOrderDetail((int) $id));
    }

    /**
     * Daftar antrean pesanan masuk untuk Kasir/Barista & Owner.
     */
    public function antreanBarista()
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['barista', 'owner'])) {
            return $this->responseHasil(403, false, 'Hanya Kasir/Barista atau Owner yang dapat mengakses antrean.');
        }

        $statusFilter = trim((string) $this->request->getGet('status'));
        $model = new MPesanan();
        $model->where('status_pembayaran', 'Lunas');
        if ($statusFilter !== '' && $statusFilter !== 'Semua') {
            $model->where('status_pesanan', $statusFilter);
        }

        $rows = $model->orderBy('id', 'DESC')->findAll();
        $result = array_map(fn(array $r) => $this->buildOrderDetail((int) $r['id']), $rows);
        return $this->responseHasil(200, true, $result);
    }

    /**
     * Mengubah status 5 tahap oleh Kasir/Barista.
     */
    public function ubahStatusBarista($id)
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['barista', 'owner'])) {
            return $this->responseHasil(403, false, 'Hanya Kasir/Barista atau Owner yang dapat mengubah status pesanan.');
        }

        $pesananModel = new MPesanan();
        $pesanan = $pesananModel->find((int) $id);
        if (!$pesanan) {
            return $this->responseHasil(404, false, 'Pesanan tidak ditemukan.');
        }

        if ($pesanan['status_pembayaran'] !== 'Lunas') {
            return $this->responseHasil(400, false, 'Pesanan belum lunas sehingga belum dapat diproses barista.');
        }

        $input = $this->getInputArray();
        $targetStatus = trim((string) ($input['status_pesanan'] ?? ''));

        if ($targetStatus === '') {
            $idx = array_search($pesanan['status_pesanan'], self::TAHAP_STATUS, true);
            $targetStatus = ($idx !== false && $idx < count(self::TAHAP_STATUS) - 1)
                ? self::TAHAP_STATUS[$idx + 1]
                : $pesanan['status_pesanan'];
        }

        if (!in_array($targetStatus, self::TAHAP_STATUS, true)) {
            return $this->responseHasil(400, false, 'Status pesanan tidak valid.');
        }

        $pesananModel->update((int) $id, ['status_pesanan' => $targetStatus]);
        return $this->responseHasil(200, true, $this->buildOrderDetail((int) $id));
    }

    /**
     * Rekap ringkasan omzet, total pesanan, dan menu terlaris khusus Owner.
     */
    public function ringkasanOwner()
    {
        $member = $this->getAuthenticatedMember();
        if (!$this->hasRole($member, ['owner'])) {
            return $this->responseHasil(403, false, 'Hanya Owner yang dapat melihat laporan penjualan.');
        }

        $periode = trim((string) ($this->request->getGet('periode') ?: 'semua'));
        $db = db_connect();

        $builder = $db->table('pesanan')->where('status_pembayaran', 'Lunas');
        if ($periode === 'hari') {
            $builder->where('DATE(created_at) = CURDATE()');
        } elseif ($periode === 'minggu') {
            $builder->where('created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)');
        }
        $orders = $builder->orderBy('id', 'DESC')->get()->getResultArray();

        $totalOmzet   = 0;
        $pesananAktif = 0;
        $orderIds     = [];
        foreach ($orders as $o) {
            $totalOmzet += (int) $o['total_bayar'];
            if ($o['status_pesanan'] !== 'Selesai') {
                $pesananAktif++;
            }
            $orderIds[] = (int) $o['id'];
        }

        $topMenu = [];
        if (!empty($orderIds)) {
            $topRows = $db->table('pesanan_item pi')
                ->select('pi.produk_id, pi.nama_produk_snapshot, SUM(pi.jumlah) AS total_terjual, SUM(pi.subtotal_item) AS total_pendapatan, p.gambar')
                ->join('produk p', 'p.id = pi.produk_id', 'left')
                ->whereIn('pi.pesanan_id', $orderIds)
                ->groupBy('pi.produk_id, pi.nama_produk_snapshot, p.gambar')
                ->orderBy('total_terjual', 'DESC')
                ->limit(5)
                ->get()
                ->getResultArray();

            foreach ($topRows as $t) {
                $topMenu[] = [
                    'produk_id'        => (int) $t['produk_id'],
                    'nama_produk'      => $t['nama_produk_snapshot'],
                    'gambar'           => $t['gambar'] ?: 'caramel_machiato.png',
                    'total_terjual'    => (int) $t['total_terjual'],
                    'total_pendapatan' => (int) $t['total_pendapatan'],
                ];
            }
        }

        $recent = array_map(
            fn(array $o) => $this->buildOrderDetail((int) $o['id']),
            array_slice($orders, 0, 10)
        );

        return $this->responseHasil(200, true, [
            'periode'       => $periode,
            'total_omzet'   => $totalOmzet,
            'total_pesanan' => count($orders),
            'pesanan_aktif' => $pesananAktif,
            'menu_terlaris' => $topMenu,
            'transaksi'     => $recent,
        ]);
    }

    private function buildOrderDetail(int $pesananId): array
    {
        $db = db_connect();
        $row = $db->table('pesanan p')
            ->select('p.*, m.nama AS nama_pelanggan, m.no_hp AS no_hp_pelanggan')
            ->join('member m', 'm.id = p.member_id')
            ->where('p.id', $pesananId)
            ->get()
            ->getRowArray();

        $items = $db->table('pesanan_item pi')
            ->select('pi.*, pr.gambar')
            ->join('produk pr', 'pr.id = pi.produk_id', 'left')
            ->where('pi.pesanan_id', $pesananId)
            ->get()
            ->getResultArray();

        $formattedItems = array_map(static function (array $it): array {
            return [
                'id'                  => (int) $it['id'],
                'produk_id'           => (int) $it['produk_id'],
                'nama_produk'         => $it['nama_produk_snapshot'],
                'gambar'              => $it['gambar'] ?: 'caramel_machiato.png',
                'harga_satuan'        => (int) $it['harga_satuan'],
                'sugar_level'         => $it['sugar_level'],
                'ice_level'           => $it['ice_level'],
                'size'                => $it['size'],
                'tambahan_harga_size' => (int) $it['tambahan_harga_size'],
                'jumlah'              => (int) $it['jumlah'],
                'subtotal_item'       => (int) $it['subtotal_item'],
            ];
        }, $items);

        return [
            'id'                  => (int) $row['id'],
            'kode_order'          => $row['kode_order'],
            'nama_pelanggan'      => $row['nama_pelanggan'],
            'no_hp_pelanggan'     => $row['no_hp_pelanggan'],
            'cara_menikmati'      => $row['cara_menikmati'],
            'nomor_meja'          => $row['nomor_meja'],
            'kode_promo_dipakai'  => $row['kode_promo_dipakai'],
            'metode_pembayaran'   => $row['metode_pembayaran'],
            'id_transaksi_wallet' => $row['id_transaksi_wallet'],
            'subtotal'            => (int) $row['subtotal'],
            'potongan_diskon'     => (int) $row['potongan_diskon'],
            'estimasi_cashback'   => (int) $row['estimasi_cashback'],
            'total_bayar'         => (int) $row['total_bayar'],
            'status_pesanan'      => $row['status_pesanan'],
            'status_pembayaran'   => $row['status_pembayaran'],
            'created_at'          => $row['created_at'],
            'items'               => $formattedItems,
        ];
    }
}
