import 'package:flutter/material.dart';
import 'package:laksana_coffee/bloc/transaksi_bloc.dart';
import 'package:laksana_coffee/config/app_colors.dart';
import 'package:laksana_coffee/helpers/currency_formatter.dart';
import 'package:laksana_coffee/model/pesanan.dart';
import 'package:laksana_coffee/widget/laksana_widgets.dart';

/// [DI LUAR MATERI] Layar Detail Pesanan Barista & Stepper 5 Tahap Interaktif.
class BaristaOrderDetailPage extends StatefulWidget {
  final PesananModel pesanan;

  const BaristaOrderDetailPage({super.key, required this.pesanan});

  @override
  State<BaristaOrderDetailPage> createState() => _BaristaOrderDetailPageState();
}

class _BaristaOrderDetailPageState extends State<BaristaOrderDetailPage> {
  static const List<String> _stages = [
    'Pesanan diterima',
    'Pesanan dikonfirmasi',
    'Sedang dibuat',
    'Siap diambil',
    'Selesai',
  ];

  late PesananModel _pesanan;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _pesanan = widget.pesanan;
  }

  String? get _nextStage {
    final idx = _stages.indexOf(_pesanan.statusPesanan);
    if (idx < 0 || idx >= _stages.length - 1) return null;
    return _stages[idx + 1];
  }

  Future<void> _setStatus(String status) async {
    setState(() => _updating = true);
    try {
      final updated = await TransaksiBloc.ubahStatusBarista(
        pesananId: _pesanan.id,
        statusBaru: status,
      );
      if (mounted) setState(() => _pesanan = updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengubah status: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeIdx = _stages.indexOf(_pesanan.statusPesanan).clamp(0, 4);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            LaksanaAppHeader(title: 'Pesanan ${_pesanan.kodeOrder}'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _pesanan.namaPelanggan,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            LaksanaStatusBadge(status: _pesanan.statusPesanan),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _pesanan.caraMenikmatiLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Progres Penyajian (Ketuk tahap untuk ubah)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(_stages.length, (i) {
                    final done = i <= activeIdx;
                    return InkWell(
                      onTap: _updating ? null : () => _setStatus(_stages[i]),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              done
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 18,
                              color: done
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _stages[i],
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight:
                                    done ? FontWeight.w700 : FontWeight.w400,
                                color: done
                                    ? AppColors.textPrimary
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const Divider(height: 24),
                  const Text(
                    'Rincian Racikan',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ..._pesanan.items.map((it) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          LaksanaProductImage(
                            gambar: it.gambar,
                            size: 44,
                            radius: 8,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${it.jumlah}× ${it.namaProduk}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  it.customRingkasan,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatRupiah(it.subtotalItem),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            if (_nextStage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: LaksanaPrimaryButton(
                  label: 'Majukan ke "$_nextStage"',
                  isLoading: _updating,
                  onPressed: () => _setStatus(_nextStage!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
