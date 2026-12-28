import '../domain/product.dart';
import '../domain/sale.dart';
import '../domain/shop_exception.dart';
import 'shop_store.dart';

/// Version en mémoire, utilisée par les tests.
class MemoryShopStore implements ShopStore {
  final Map<String, Product> _products = {};
  final List<Sale> _sales = [];

  @override
  Future<List<Product>> products() async => _products.values.toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  @override
  Future<void> addProduct(Product product) async {
    final name = product.name.toLowerCase();
    if (_products.values.any((p) => p.name.toLowerCase() == name)) {
      throw DuplicateProductException(product.name);
    }
    _products[product.id] = product;
  }

  @override
  Future<void> addStock(String productId, int quantity) async {
    if (quantity <= 0) {
      throw const InvalidInputException('La quantité doit être positive');
    }
    final product = _products[productId];
    if (product == null) throw const InvalidInputException('Produit inconnu');
    _products[productId] = product.withStock(product.stock + quantity);
  }

  @override
  Future<void> recordSale(Sale sale) async {
    // On vérifie toutes les lignes avant d'en modifier une seule.
    for (final line in sale.lines) {
      if ((_products[line.productId]?.stock ?? 0) < line.quantity) {
        throw InsufficientStockException(line.productName);
      }
    }
    for (final line in sale.lines) {
      final product = _products[line.productId]!;
      _products[line.productId] =
          product.withStock(product.stock - line.quantity);
    }
    _sales.add(sale);
  }

  @override
  Future<List<Sale>> sales() async => _sales.reversed.toList();

  @override
  Future<List<Sale>> pendingSales() async =>
      _sales.where((sale) => !sale.synced).toList();

  @override
  Future<void> markSynced(String saleId) async {
    final index = _sales.indexWhere((sale) => sale.id == saleId);
    if (index >= 0) _sales[index] = _sales[index].asSynced();
  }
}
