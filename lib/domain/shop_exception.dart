/// Erreur métier dont le message peut être montré tel quel à l'utilisateur.
sealed class ShopException implements Exception {
  const ShopException(this.message);

  final String message;

  @override
  String toString() => message;
}

class InsufficientStockException extends ShopException {
  const InsufficientStockException(String productName)
      : super('Stock insuffisant : $productName');
}

class DuplicateProductException extends ShopException {
  const DuplicateProductException(String name)
      : super('Le produit « $name » existe déjà');
}

class InvalidInputException extends ShopException {
  const InvalidInputException(super.message);
}
