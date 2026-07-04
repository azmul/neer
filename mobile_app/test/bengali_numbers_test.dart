import 'package:flutter_test/flutter_test.dart';
import 'package:neer/core/utils/bengali_numbers.dart';

void main() {
  group('Bn.of', () {
    test('converts single digits', () {
      expect(Bn.of(6), '৬');
      expect(Bn.of(0), '০');
    });

    test('converts multi-digit numbers and preserves separators', () {
      expect(Bn.of(2026), '২০২৬');
      expect(Bn.of('9:41'), '৯:৪১');
    });
  });

  group('Bn.taka', () {
    test('formats with Taka sign and thousands grouping', () {
      expect(Bn.taka(600), '৳৬০০');
      expect(Bn.taka(2500), '৳২,৫০০');
      expect(Bn.taka(1800), '৳১,৮০০');
    });
  });
}
