import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/promo.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';
import 'package:laksana_coffee/widget/success_dialog.dart';
import 'package:laksana_coffee/widget/warning_dialog.dart';

/// [DI LUAR MATERI] Halaman Kelola Promo & Voucher Owner (sesuai DESIGN.md).
class OwnerPromoListPage extends StatefulWidget {
  const OwnerPromoListPage({super.key});

  @override
  State<OwnerPromoListPage> createState() => _OwnerPromoListPageState();
}

class _OwnerPromoListPageState extends State<OwnerPromoListPage> {
  late Future<List<Promo>> _futurePromos;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _futurePromos = TransaksiBloc.getPromos();
  }

  Future<void> _toggleAktif(Promo p, bool value) async {
    try {
      await TransaksiBloc.simpanPromoOwner(
        id: p.id,
        kodePromo: p.kodePromo,
        judul: p.judul,
        deskripsi: p.deskripsi,
        tipePromo: p.tipePromo,
        nilaiPersen: p.nilaiPersen,
        maksPotongan: p.maksPotongan,
        minBelanja: p.minBelanja,
        isAktif: value,
      );
      if (mounted) setState(_load);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah status promo: $e')),
        );
      }
    }
  }

  Future<void> _openForm([Promo? promo]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => OwnerPromoFormPage(promo: promo)),
    );
    if (saved == true && mounted) setState(_load);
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
                'Kelola Promo',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Promo>>(
                future: _futurePromos,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }
                  if (snapshot.hasError) {
                    return LaksanaErrorState(
                      message: 'Gagal memuat daftar promo.',
                      onRetry: () => setState(_load),
                    );
                  }
                  final promos = snapshot.data ?? [];
                  if (promos.isEmpty) {
                    return const LaksanaEmptyState(
                      message: 'Belum ada promo terdaftar.',
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async => setState(_load),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: promos.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, idx) {
                        final p = promos[idx];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.voucherTrackBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      p.kodePromo,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textInverse,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      p.judul,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: p.isAktif,
                                    activeThumbColor: AppColors.primary,
                                    onChanged: (v) => _toggleAktif(p, v),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p.deskripsi,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Text(
                                    'Min. ${formatRupiah(p.minBelanja)} • Berlaku ${p.berlakuSampai}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () => _openForm(p),
                                    child: const Text(
                                      'Ubah Aturan',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
              child: LaksanaPrimaryButton(
                label: 'Tambah Promo',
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

class OwnerPromoFormPage extends StatefulWidget {
  final Promo? promo;

  const OwnerPromoFormPage({super.key, this.promo});

  @override
  State<OwnerPromoFormPage> createState() => _OwnerPromoFormPageState();
}

class _OwnerPromoFormPageState extends State<OwnerPromoFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kodeCtrl =
      TextEditingController(text: widget.promo?.kodePromo ?? '');
  late final TextEditingController _judulCtrl =
      TextEditingController(text: widget.promo?.judul ?? '');
  late final TextEditingController _deskCtrl =
      TextEditingController(text: widget.promo?.deskripsi ?? '');
  late final TextEditingController _nilaiCtrl = TextEditingController(
    text: widget.promo?.nilaiPersen.toString() ?? '20',
  );
  late final TextEditingController _maksCtrl = TextEditingController(
    text: widget.promo?.maksPotongan.toString() ?? '0',
  );
  late final TextEditingController _minCtrl = TextEditingController(
    text: widget.promo?.minBelanja.toString() ?? '0',
  );
  late String _tipe;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tipe = widget.promo?.tipePromo ?? 'diskon_persen';
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _judulCtrl.dispose();
    _deskCtrl.dispose();
    _nilaiCtrl.dispose();
    _maksCtrl.dispose();
    _minCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await TransaksiBloc.simpanPromoOwner(
        id: widget.promo?.id,
        kodePromo: _kodeCtrl.text.trim().toUpperCase(),
        judul: _judulCtrl.text.trim(),
        deskripsi: _deskCtrl.text.trim(),
        tipePromo: _tipe,
        nilaiPersen: int.tryParse(_nilaiCtrl.text.trim()) ?? 20,
        maksPotongan: int.tryParse(_maksCtrl.text.trim()) ?? 0,
        minBelanja: int.tryParse(_minCtrl.text.trim()) ?? 0,
        isAktif: widget.promo?.isAktif ?? true,
      );
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => SuccessDialog(
          description: 'Aturan promo berhasil disimpan.',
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
              title: widget.promo == null ? 'Tambah Promo' : 'Ubah Promo',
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
                      _field('Kode Promo', _kodeCtrl, 'LAKSANA20'),
                      _field('Judul Promo', _judulCtrl, 'Promo Laksana Diskon 20%'),
                      _field('Deskripsi', _deskCtrl, 'Potongan langsung subtotal'),
                      const Text(
                        'Jenis Promo',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(
                              'Diskon (%)',
                              style: TextStyle(
                                fontSize: 11,
                                color: _tipe == 'diskon_persen'
                                    ? AppColors.textInverse
                                    : AppColors.textPrimary,
                              ),
                            ),
                            selected: _tipe == 'diskon_persen',
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            onSelected: (_) =>
                                setState(() => _tipe = 'diskon_persen'),
                          ),
                          ChoiceChip(
                            label: Text(
                              'Cashback (%)',
                              style: TextStyle(
                                fontSize: 11,
                                color: _tipe == 'cashback_persen'
                                    ? AppColors.textInverse
                                    : AppColors.textPrimary,
                              ),
                            ),
                            selected: _tipe == 'cashback_persen',
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            onSelected: (_) =>
                                setState(() => _tipe = 'cashback_persen'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _field('Persentase (%)', _nilaiCtrl, '20', num: true),
                      _field('Minimal Belanja (Rp)', _minCtrl, '0', num: true),
                      _field('Maksimal Potongan/Cashback (Rp)', _maksCtrl, '30000', num: true),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: LaksanaPrimaryButton(
                label: 'Simpan Promo',
                isLoading: _saving,
                onPressed: _simpan,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint, {bool num = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: ctrl,
            keyboardType: num ? TextInputType.number : TextInputType.text,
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
