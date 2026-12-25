import 'package:flutter_test/flutter_test.dart';
import 'package:spot_wfc/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats Rupiah amounts with thousand separators', () {
      expect(CurrencyFormatter.formatRupiah(0), 'Rp0');
      expect(CurrencyFormatter.formatRupiah(950), 'Rp950');
      expect(CurrencyFormatter.formatRupiah(18000), 'Rp18.000');
      expect(CurrencyFormatter.formatRupiah(1250000), 'Rp1.250.000');
      expect(CurrencyFormatter.formatRupiah(-5000), '-Rp5.000');
    });

    test('formats compact minimum price labels', () {
      expect(CurrencyFormatter.formatCompactPrice(0), 'Harga belum tersedia');
      expect(CurrencyFormatter.formatCompactPrice(800), 'Mulai Rp800');
      expect(CurrencyFormatter.formatCompactPrice(20000), 'Mulai Rp20rb');
      expect(CurrencyFormatter.formatCompactPrice(18500), 'Mulai Rp18,5rb');
    });
  });
}
