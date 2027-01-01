import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laksana_coffee/helpers/api_url.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/ewallet.dart';
import 'package:laksana_coffee/model/favorit_item.dart';
import 'package:laksana_coffee/model/login.dart';
import 'package:laksana_coffee/model/pesanan.dart';
import 'package:laksana_coffee/model/produk.dart';
import 'package:laksana_coffee/model/promo.dart';
import 'package:laksana_coffee/state/cart_notifier.dart';
import 'package:laksana_coffee/ui/auth/login_page.dart';
import 'package:laksana_coffee/ui/auth/welcome_page.dart';
import 'package:laksana_coffee/ui/customer/detail_pembayaran_page.dart';
import 'package:laksana_coffee/ui/customer/keranjang_page.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

void main() {
  group('Logika Keranjang & Kustomisasi Minuman', () {
    const dipsy = Produk(
      id: 2,
      kodeProduk: 'LC-COF-02',
      namaProduk: 'Dipsy',
      kategori: 'Coffee',
      hargaProduk: 23000,
      isTersedia: true,
    );

    const croissant = Produk(
      id: 10,
      kodeProduk: 'LC-SNK-01',
      namaProduk: 'Almond Croissant',
      kategori: 'Snack',
      hargaProduk: 23000,
      isTersedia: true,
    );

    test('Large menambah Rp5.000 pada minuman dan Snack tidak kena tambahan', () {
      final cart = CartNotifier();
      cart.tambahItem(dipsy, size: 'Large', jumlah: 2);
      cart.tambahItem(croissant, size: 'Large', jumlah: 1);

      // Dipsy Large: (23000 + 5000) * 2 = 56000; Croissant: 23000
      expect(cart.subtotal, 79000);
      expect(cart.totalJumlahItem, 3);
    });

    test('Menu habis tidak dapat masuk ke keranjang', () {
      final cart = CartNotifier();
      const habis = Produk(
        id: 5,
        namaProduk: 'Rena',
        kategori: 'Coffee',
        hargaProduk: 25000,
        isTersedia: false,
      );
      cart.tambahItem(habis);
      expect(cart.isEmpty, isTrue);
    });
  });

  group('Aturan Promo Ganda Non-Stackable & Validasi Saldo E-Wallet', () {
    const caramel = Produk(
      id: 3,
      namaProduk: 'Caramel Machiato',
      kategori: 'Coffee',
      hargaProduk: 25000,
      isTersedia: true,
    );

    const diskon20 = Promo(
      id: 1,
      kodePromo: 'LAKSANA20',
      judul: 'Promo Laksana Diskon 20%',
      deskripsi: 'Potongan langsung 20%',
      tipePromo: 'diskon_persen',
      nilaiPersen: 20,
      maksPotongan: 0,
      minBelanja: 0,
      berlakuSampai: '2027-12-31',
    );

    const cashback30 = Promo(
      id: 2,
      kodePromo: 'CASHBACK30',
      judul: 'Cashback 30% s/d 30RB',
      deskripsi: 'Min. pembelian Rp60.000',
      tipePromo: 'cashback_persen',
      nilaiPersen: 30,
      maksPotongan: 30000,
      minBelanja: 60000,
      berlakuSampai: '2027-12-31',
    );

    test('LAKSANA20 memotong subtotal 20% dan mengganti voucher sebelumnya', () {
      final cart = CartNotifier();
      cart.tambahItem(caramel, jumlah: 2); // 50.000

      cart.pilihPromo(cashback30);
      expect(cart.promoMemenuhiSyarat, isFalse);
      expect(cart.kekuranganMinimumVoucher, 10000);
      expect(cart.estimasiCashback, 0);

      // Pilih LAKSANA20 (non-stackable)
      cart.pilihPromo(diskon20);
      expect(cart.potonganDiskon, 10000);
      expect(cart.estimasiCashback, 0);
      expect(cart.totalBayar, 40000);
    });

    test('CASHBACK30 aktif di Rp75.000 tanpa memotong total bayar dan cap 30rb', () {
      final cart = CartNotifier();
      cart.tambahItem(caramel, jumlah: 3); // 75.000
      cart.pilihPromo(cashback30);

      expect(cart.promoMemenuhiSyarat, isTrue);
      expect(cart.estimasiCashback, 22500);
      expect(cart.potonganDiskon, 0);
      expect(cart.totalBayar, 75000);

      cart.tambahItem(caramel, jumlah: 3); // total 150.000 -> 30% = 45.000 -> cap 30.000
      expect(cart.estimasiCashback, 30000);
    });

    test('Validasi Dine-in wajib nomor meja dan cek kecukupan saldo E-Wallet', () {
      final cart = CartNotifier();
      cart.tambahItem(caramel, jumlah: 2); // 50.000

      cart.setCaraMenikmati('Dine-in');
      expect(cart.bisaBuatPesanan(223000), isFalse); // nomor meja kosong

      cart.setNomorMeja('04');
      expect(cart.bisaBuatPesanan(223000), isTrue); // OVO Rp223.000 cukup
      expect(cart.bisaBuatPesanan(30000), isFalse); // DANA Rp30.000 kurang
    });

    test('kosongkanKeranjang mereset item, promo, mode Dine-in, dan nomor meja',
        () {
      final cart = CartNotifier();
      cart.tambahItem(caramel, jumlah: 2);
      cart.setCaraMenikmati('Dine-in');
      cart.setNomorMeja('12');
      cart.setMetodePembayaran('DANA');
      cart.pilihPromo(diskon20);

      cart.kosongkanKeranjang();

      expect(cart.isEmpty, isTrue);
      expect(cart.caraMenikmati, 'Pickup');
      expect(cart.nomorMeja, isNull);
      expect(cart.promoAktif, isNull);
      expect(cart.metodePembayaran, 'OVO');
    });
  });

  group('Parsing JSON Model & Format Rupiah', () {
    test('formatRupiah memformat angka ribuan dengan titik', () {
      expect(formatRupiah(25000), 'Rp25.000');
      expect(formatRupiah(1250000, withSpace: true), 'Rp 1.250.000');
    });

    test('Login.fromJson & Produk.fromJson membaca payload CI4 dengan akurat', () {
      final login = Login.fromJson({
        'code': 200,
        'status': true,
        'data': {
          'token': 'abc123',
          'user': {
            'id': 2,
            'nama': 'Barista Laksana',
            'email': 'barista@laksanacoffee.test',
            'no_hp': '081200000002',
            'role': 'barista',
          },
        },
      });
      expect(login.token, 'abc123');
      expect(login.user?.role, 'barista');

      final produk = Produk.fromJson({
        'id': 2,
        'kode_produk': 'LC-COF-02',
        'nama_produk': 'Dipsy',
        'kategori': 'Coffee',
        'deskripsi': 'Espresso, Avocado',
        'harga': 23000,
        'rating': 4.9,
        'gambar': 'dipsy.png',
        'is_new': 0,
        'is_promo': 0,
        'is_tersedia': 1,
      });
      expect(produk.namaProduk, 'Dipsy');
      expect(produk.hargaProduk, 23000);
      expect(produk.isTersedia, isTrue);

      final pesanan = PesananModel.fromJson({
        'id': 1,
        'kode_order': '#A0124',
        'nama_pelanggan': 'Kelompok 1',
        'no_hp_pelanggan': '081234567890',
        'cara_menikmati': 'Dine-in',
        'nomor_meja': '04',
        'metode_pembayaran': 'OVO',
        'subtotal': 50000,
        'potongan_diskon': 10000,
        'estimasi_cashback': 0,
        'total_bayar': 40000,
        'status_pesanan': 'Sedang dibuat',
        'status_pembayaran': 'Lunas',
        'created_at': '2026-12-31 10:00:00',
        'items': [],
      });
      expect(pesanan.caraMenikmatiLabel, 'Dine-in • Meja 04');
      expect(pesanan.totalBayar, 40000);

      final promo = Promo.fromJson({
        'id': 2,
        'kode_promo': 'CASHBACK30',
        'judul': 'Cashback 30% s/d 30RB',
        'deskripsi': 'Min. Rp60.000',
        'tipe_promo': 'cashback_persen',
        'nilai_persen': 30,
        'maks_potongan': 30000,
        'min_belanja': 60000,
        'berlaku_sampai': '2027-12-31',
        'is_aktif': 1,
      });
      expect(promo.isCashback, isTrue);
      expect(promo.isAktif, isTrue);

      final wallet = Ewallet.fromJson({
        'id': 1,
        'kode_wallet': 'OVO',
        'nama_wallet': 'OVO',
        'saldo': 223000,
        'warna_hex': '#4B2D83',
      });
      expect(wallet.saldo, 223000);

      final fav = FavoritItem.fromJson({
        'id': 4,
        'produk_id': 3,
        'nama_produk': 'Caramel Machiato',
        'deskripsi': 'Espresso',
        'kategori': 'Coffee',
        'gambar': 'caramel_machiato.png',
        'harga_dasar': 25000,
        'harga_total': 30000,
        'sugar_level': 'Less',
        'ice_level': 'Less Ice',
        'size': 'Large',
        'is_tersedia': 1,
      });
      expect(fav.hargaTotal, 30000);
      expect(fav.size, 'Large');

      final ringkasan = OwnerRingkasan.fromJson({
        'periode': 'hari',
        'total_omzet': 75000,
        'total_pesanan': 1,
        'pesanan_aktif': 1,
        'menu_terlaris': [
          {
            'produk_id': 3,
            'nama_produk': 'Caramel Machiato',
            'gambar': 'caramel_machiato.png',
            'total_terjual': 3,
            'total_pendapatan': 75000,
          },
        ],
        'transaksi': [],
      });
      expect(ringkasan.totalOmzet, 75000);
      expect(ringkasan.menuTerlaris.first.namaProduk, 'Caramel Machiato');
    });
  });

  group('Widget Test Halaman Auth Utama', () {
    testWidgets('WelcomePage menampilkan LAKSANA COFFEE, Sign Up, dan Log-in',
        (tester) async {
      final cart = CartNotifier();
      await tester.pumpWidget(
        MaterialApp(home: WelcomePage(cart: cart)),
      );
      expect(find.text('LAKSANA COFFEE'), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);
      expect(find.text('Log-in'), findsOneWidget);
    });

    testWidgets('LoginPage memvalidasi input kosong saat tombol Masuk ditekan',
        (tester) async {
      final cart = CartNotifier();
      await tester.pumpWidget(
        MaterialApp(home: LoginPage(cart: cart)),
      );
      await tester.tap(find.text('Masuk'));
      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
    });

    testWidgets('DetailPembayaranPage menampilkan countdown dan nominal total',
        (tester) async {
      final cart = CartNotifier();
      const pesanan = PesananModel(
        id: 10,
        kodeOrder: '#A0134',
        namaPelanggan: 'Kelompok 1',
        noHpPelanggan: '081234567890',
        caraMenikmati: 'Pickup',
        metodePembayaran: 'OVO',
        subtotal: 50000,
        potonganDiskon: 10000,
        estimasiCashback: 0,
        totalBayar: 40000,
        statusPesanan: 'Pesanan diterima',
        statusPembayaran: 'Menunggu',
        createdAt: '2027-01-01 10:00:00',
        items: [],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: DetailPembayaranPage(
            pesanan: pesanan,
            cart: cart,
            walletBalance: 223000,
          ),
        ),
      );

      expect(ApiUrl.baseUrl, isNotEmpty);
      expect(find.text('Menunggu pembayaran'), findsOneWidget);
      expect(find.text('03:26'), findsOneWidget);
      expect(find.text('Bayar dengan OVO'), findsOneWidget);

      await tester.pump(const Duration(seconds: 206));
      expect(find.text('00:00'), findsOneWidget);
      await tester.tap(find.text('Bayar dengan OVO'));
      await tester.pump();
      expect(
        find.text(
          'Batas waktu pembayaran berakhir. Silakan buat pesanan ulang.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('KeranjangPage empty state & LaksanaErrorState retry berfungsi',
        (tester) async {
      final cart = CartNotifier();
      await tester.pumpWidget(
        MaterialApp(home: KeranjangPage(cart: cart)),
      );
      expect(find.text('Keranjangmu kosong'), findsOneWidget);

      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaksanaErrorState(
              message: 'Gagal memuat data',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      expect(find.text('Gagal memuat data'), findsOneWidget);
      await tester.tap(find.text('Coba lagi'));
      expect(retried, isTrue);
    });
  });
}
