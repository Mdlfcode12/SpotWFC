/// Pure Dart Indonesian Rupiah formatting helpers.
abstract final class CurrencyFormatter {
  /// Formats an integer amount into `'Rp18.000'`.
  static String formatRupiah(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }

    final prefix = isNegative ? '-Rp' : 'Rp';
    return '$prefix${buffer.toString()}';
  }

  /// Formats an integer amount into a compact minimum-price label, e.g.
  /// `'Mulai Rp18rb'` or `'Mulai Rp18,5rb'`.
  static String formatCompactPrice(int amount) {
    if (amount <= 0) {
      return 'Harga belum tersedia';
    }
    if (amount < 1000) {
      return 'Mulai ${formatRupiah(amount)}';
    }
    if (amount % 1000 == 0) {
      return 'Mulai Rp${amount ~/ 1000}rb';
    }
    final thousands = amount / 1000;
    final formatted = thousands.toStringAsFixed(1).replaceAll('.', ',');
    return 'Mulai Rp${formatted}rb';
  }
}
