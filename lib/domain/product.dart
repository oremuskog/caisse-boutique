import 'shop_exception.dart';

/// Produit vendu en boutique. Le prix est un entier : le franc CFA n'a pas
/// de centimes, on évite ainsi les erreurs d'arrondi des nombres à virgule.
class Product {
  Product({
    required this.id,
    required String name,
    required this.priceFcfa,
    required this.stock,
  }) : name = name.trim() {
    if (this.name.isEmpty) {
      throw const InvalidInputException('Le nom est obligatoire');
    }
    if (priceFcfa <= 0) {
      throw const InvalidInputException('Le prix doit être supérieur à zéro');
    }
    if (stock < 0) {
      throw const InvalidInputException('Le stock ne peut pas être négatif');
    }
  }

  final String id;
  final String name;
  final int priceFcfa;
  final int stock;

  Product withStock(int newStock) =>
      Product(id: id, name: name, priceFcfa: priceFcfa, stock: newStock);
}
