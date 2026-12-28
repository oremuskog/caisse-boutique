import '../domain/product.dart';
import '../domain/sale.dart';

/// Stockage local de la boutique. L'interface ignore SQLite : les écrans et
/// la synchronisation se testent avec une version en mémoire.
abstract interface class ShopStore {
  /// Produits triés par nom.
  Future<List<Product>> products();

  /// Lève [DuplicateProductException] si le nom existe déjà.
  Future<void> addProduct(Product product);

  Future<void> addStock(String productId, int quantity);

  /// Enregistre la vente ET décrémente le stock, ou ne fait rien du tout.
  /// Lève [InsufficientStockException] si une ligne dépasse le stock.
  Future<void> recordSale(Sale sale);

  /// Ventes, de la plus récente à la plus ancienne.
  Future<List<Sale>> sales();

  /// Ventes non envoyées, dans l'ordre où elles ont été faites.
  Future<List<Sale>> pendingSales();

  Future<void> markSynced(String saleId);
}
