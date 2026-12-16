import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/money.dart';

void main() {
  test('formats positive amounts with currency and thousand separators', () {
    expect(formatMoney(0, 'USD'), 'USD 0.00');
    expect(formatMoney(12.5, 'USD'), 'USD 12.50');
    expect(formatMoney(1240.5, 'USD'), 'USD 1,240.50');
    expect(formatMoney(1000000.05, 'ZAR'), 'ZAR 1,000,000.05');
  });

  test('formats negative amounts with a leading minus sign', () {
    expect(formatMoney(-20, 'USD'), '-USD 20.00');
    expect(formatMoney(-1250.75, 'GBP'), '-GBP 1,250.75');
  });

  test('pads single-digit cents and rounds half-up', () {
    expect(formatMoney(9.01, 'USD'), 'USD 9.01');
    expect(formatMoney(4.994, 'USD'), 'USD 4.99');
  });
}
