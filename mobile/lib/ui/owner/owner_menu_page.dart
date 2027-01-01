import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/produk_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/produk.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';
import 'package:laksana_coffee/widget/success_dialog.dart';
import 'package:laksana_coffee/widget/warning_dialog.dart';

/// Halaman Kelola Menu Owner — adaptasi CRUD Produk Pertemuan 11-14 dalam DESIGN.md.
class OwnerMenuListPage extends StatefulWidget {
  const OwnerMenuListPage({super.key});

  @override
  State<OwnerMenuListPage> createState() => _OwnerMenuListPageState();
}

class _OwnerMenuListPageState extends State<OwnerMenuListPage> {
  final _searchCtrl = TextEditingController();
  String _cat = 'Semua';
  late Future<List<Produk>> _futureProduk;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _load() {
    _futureProduk = ProdukBloc.getProduks();
  }

  Future<void> _openForm([Produk? produk]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => OwnerMenuFormPage(produk: produk)),
    );
    if (saved == true && mounted) setState(_load);
  }

  Future<void> _hapus(Produk p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Menu?'),
        content: Text('Yakin ingin menghapus "${p.namaProduk}" dari katalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ProdukBloc.deleteProduk(id: p.id!);
      if (mounted) setState(_load);
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => WarningDialog(description: e.toString()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Text(
                'Kelola Menu',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 17,
                      color: AppColors.iconSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 12.5),
                        decoration: const InputDecoration(
                          hintText: 'Cari menu',
                          hintStyle: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 30,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  const cats = ['Semua', 'Coffee', 'Non Coffee', 'Snack'];
                  final c = cats[idx];
                  final active = c == _cat;
                  return GestureDetector(
                    onTap: () => setState(() => _cat = c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: active ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? AppColors.textInverse
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: FutureBuilder<List<Produk>>(
                future: _futureProduk,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }
                  if (snapshot.hasError) {
                    return LaksanaErrorState(
                      message: 'Gagal memuat katalog menu.',
                      onRetry: () => setState(_load),
                    );
                  }
                  final q = _searchCtrl.text.trim().toLowerCase();
                  final list = (snapshot.data ?? []).where((p) {
                    final matchC = _cat == 'Semua' || p.kategori == _cat;
                    final matchQ = q.isEmpty ||
                        (p.namaProduk ?? '').toLowerCase().contains(q);
                    return matchC && matchQ;
                  }).toList();

                  if (list.isEmpty) {
                    return const LaksanaEmptyState(
                      message: 'Belum ada menu pada kategori ini.',
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 84),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(height: 16),
                    itemBuilder: (context, idx) {
                      final p = list[idx];
                      return Row(
                        children: [
                          LaksanaProductImage(
                            gambar: p.gambar,
                            size: 52,
                            radius: 8,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        p.namaProduk ?? '',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    LaksanaStatusBadge(
                                      status: p.isTersedia ? 'Tersedia' : 'Habis',
                                    ),
                                  ],
                                ),
                                Text(
                                  '${p.kodeProduk} • ${p.kategori} • ${formatRupiah(p.hargaProduk ?? 0)}',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            onPressed: () => _openForm(p),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: AppColors.error,
                            ),
                            onPressed: () => _hapus(p),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
              child: LaksanaPrimaryButton(
                label: 'Tambah Menu',
                leadingIcon: Icons.add_rounded,
                onPressed: () => _openForm(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OwnerMenuFormPage extends StatefulWidget {
  final Produk? produk;

  const OwnerMenuFormPage({super.key, this.produk});

  @override
  State<OwnerMenuFormPage> createState() => _OwnerMenuFormPageState();
}

class _OwnerMenuFormPageState extends State<OwnerMenuFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kodeCtrl = TextEditingController(
    text: widget.produk?.kodeProduk ?? '',
  );
  late final TextEditingController _namaCtrl = TextEditingController(
    text: widget.produk?.namaProduk ?? '',
  );
  late final TextEditingController _hargaCtrl = TextEditingController(
    text: widget.produk?.hargaProduk?.toString() ?? '',
  );
  late final TextEditingController _deskCtrl = TextEditingController(
    text: widget.produk?.deskripsi ?? '',
  );

  late String _kategori;
  late bool _isNew;
  late bool _isTersedia;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _kategori = widget.produk?.kategori ?? 'Coffee';
    _isNew = widget.produk?.isNew ?? true;
    _isTersedia = widget.produk?.isTersedia ?? true;
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _namaCtrl.dispose();
    _hargaCtrl.dispose();
    _deskCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final payload = Produk(
      id: widget.produk?.id,
      kodeProduk: _kodeCtrl.text.trim(),
      namaProduk: _namaCtrl.text.trim(),
      kategori: _kategori,
      deskripsi: _deskCtrl.text.trim(),
      hargaProduk: int.tryParse(_hargaCtrl.text.trim()) ?? 25000,
      gambar: widget.produk?.gambar ?? 'caramel_machiato.png',
      isNew: _isNew,
      isTersedia: _isTersedia,
    );

    try {
      if (widget.produk == null) {
        await ProdukBloc.addProduk(produk: payload);
      } else {
        await ProdukBloc.updateProduk(produk: payload);
      }
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => SuccessDialog(
          description: 'Data menu berhasil disimpan ke database.',
          okClick: () => Navigator.of(context).pop(true),
        ),
      );
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => WarningDialog(description: e.toString()),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            LaksanaAppHeader(
              title: widget.produk == null ? 'Tambah Menu' : 'Ubah Menu',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _field('Kode Produk', _kodeCtrl, 'Contoh: LC-COF-08'),
                      _field('Nama Menu', _namaCtrl, 'Contoh: Matcha Espresso'),
                      const Text(
                        'Kategori',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: ['Coffee', 'Non Coffee', 'Snack'].map((c) {
                          final active = c == _kategori;
                          return ChoiceChip(
                            label: Text(
                              c,
                              style: TextStyle(
                                fontSize: 11,
                                color: active
                                    ? AppColors.textInverse
                                    : AppColors.textPrimary,
                              ),
                            ),
                            selected: active,
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            onSelected: (_) => setState(() => _kategori = c),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      _field(
                        'Harga (Rp)',
                        _hargaCtrl,
                        '25000',
                        keyboard: TextInputType.number,
                      ),
                      _field('Komposisi / Deskripsi', _deskCtrl, 'Espresso, Milk, ...'),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppColors.primary,
                        title: const Text('Tandai sebagai Menu Baru ("New")', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        value: _isNew,
                        onChanged: (v) => setState(() => _isNew = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppColors.primary,
                        title: const Text('Menu Tersedia di Katalog', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        value: _isTersedia,
                        onChanged: (v) => setState(() => _isTersedia = v),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: LaksanaPrimaryButton(
                label: 'Simpan Menu',
                isLoading: _saving,
                onPressed: _simpan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl,
    String hint, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            keyboardType: keyboard,
            style: const TextStyle(fontSize: 13),
            validator: (v) => v == null || v.trim().isEmpty ? '$label wajib diisi' : null,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
