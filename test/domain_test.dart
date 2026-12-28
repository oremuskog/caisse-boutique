import 'package:caisse_boutique/domain/cart.dart';
import 'package:caisse_boutique/domain/formatting.dart';
import 'package:caisse_boutique/domain/product.dart';
import 'package:caisse_boutique/domain/shop_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final rice = Product(id: 'riz', name: 'Riz 5 kg', priceFcfa: 4500, stock: 2);

  test('le total additionne les quantités', () {
    final cart = Cart()
      ..add(rice)
      ..add(rice);
    expect(cart.quantityOf('riz'), 2);
    expect(cart.totalFcfa, 9000);
  });

  test('le panier refuse de dépasser le stock', () {
    final cart = Cart()
      ..add(rice)
      ..add(rice);
    expect(() => cart.add(rice), throwsA(isA<InsufficientStockException>()));
    expect(cart.quantityOf('riz'), 2);
  });

  test('retirer le dernier article vide le panier', () {
    final cart = Cart()..add(rice);
    cart.removeOne('riz');
    expect(cart.isEmpty, true);
  });

  test('un produit invalide est refusé', () {
    expect(
      () => Product(id: 'x', name: '  ', priceFcfa: 100, stock: 1),
      throwsA(isA<InvalidInputException>()),
    );
    expect(
      () => Product(id: 'x', name: 'Sel', priceFcfa: 0, stock: 1),
      throwsA(isA<InvalidInputException>()),
    );
  });

  test('les montants sont lisibles', () {
    expect(formatFcfa(500), '500 FCFA');
    expect(formatFcfa(12500), '12 500 FCFA');
    expect(formatFcfa(1234567), '1 234 567 FCFA');
  });
}
