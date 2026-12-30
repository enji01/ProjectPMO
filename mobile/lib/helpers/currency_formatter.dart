/// [DI LUAR MATERI] Helper pemformatan angka ke mata uang Rupiah (contoh: Rp25.000).
String formatRupiah(int amount, {bool withSpace = false}) {
  final str = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < str.length; i++) {
    final reversedIndex = str.length - i;
    buffer.write(str[i]);
    if (reversedIndex > 1 && reversedIndex % 3 == 1) {
      buffer.write('.');
    }
  }
  final prefix = amount < 0 ? '-Rp' : 'Rp';
  final gap = withSpace ? ' ' : '';
  return '$prefix$gap${buffer.toString()}';
}
