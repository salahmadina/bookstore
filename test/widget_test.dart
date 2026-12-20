import 'package:flutter_test/flutter_test.dart';
import 'package:bookstore/models/product.dart';
import 'package:bookstore/utils/format.dart';
import 'package:bookstore/utils/validators.dart';

// Simple tests for the logic that does not need Firebase.
// Run them with: flutter test
void main() {
  group('validators', () {
    test('email', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('abc'), isNotNull);
      expect(validateEmail('a@b'), isNotNull);
      expect(validateEmail('a b@c.com'), isNotNull);
      expect(validateEmail('ahmed@mail.com'), isNull);
    });

    test('password', () {
      expect(validatePassword('123'), isNotNull);
      expect(validatePassword('123456'), isNull);
    });

    test('name', () {
      expect(validateName('  '), isNotNull);
      expect(validateName('Sara'), isNull);
    });
  });

  test('formatPrice', () {
    expect(formatPrice(180), '180 EGP');
    expect(formatPrice(99.6), '100 EGP');
  });

  test('Product.fromMap fills missing fields', () {
    final p = Product.fromMap('x1', {'title': 'Book', 'price': 50});
    expect(p.id, 'x1');
    expect(p.title, 'Book');
    expect(p.author, '');
    expect(p.price, 50.0);
  });
}
