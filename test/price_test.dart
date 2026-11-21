import 'package:flutter_test/flutter_test.dart';
import 'package:rythmo/screens_pro.dart';

void main() {
  test('Yıllık paketin aylık tutarı mağaza fiyat biçimiyle yazılır', () {
    expect(priceLike('₺499,99', 499.99 / 12, 'TRY'), '₺41,67');
    expect(priceLike('1.299,99 TL', 1299.99 / 12, 'TRY'), '108,33 TL');
    expect(priceLike(r'$29.99', 29.99 / 12, 'USD'), r'$2.50');
    expect(priceLike('29,99 €', 29.99 / 12, 'EUR'), '2,50 €');
    expect(priceLike('¥3,000', 3000 / 12, 'JPY'), '¥250');
    expect(priceLike('Free', 1, 'USD'), '1.00 USD');
  });
}
