import 'product.dart';
import 'sale.dart';
import 'shop_exception.dart';

/// Panier en cours. Refuse de dépasser le stock connu.
class Cart {
  final Map<String, SaleLine> _lines = {};

  List<SaleLine> get lines => List.unmodifiable(_lines.values);
  bool get isEmpty => _lines.isEmpty;
  int get totalFcfa =>
      _lines.values.fold(0, (sum, line) => sum + line.totalFcfa);

  int quantityOf(String productId) => _lines[productId]?.quantity ?? 0;

  void add(Product product) {
    final quantity = quantityOf(product.id) + 1;
    if (quantity > product.stock) {
      throw InsufficientStockException(product.name);
    }
    _lines[product.id] = SaleLine(
      productId: product.id,
      productName: product.name,
      unitPriceFcfa: product.priceFcfa,
      quantity: quantity,
    );
  }

  void removeOne(String productId) {
    final line = _lines[productId];
    if (line == null) return;
    if (line.quantity == 1) {
      _lines.remove(productId);
      return;
    }
    _lines[productId] = SaleLine(
      productId: line.productId,
      productName: line.productName,
      unitPriceFcfa: line.unitPriceFcfa,
      quantity: line.quantity - 1,
    );
  }

  void clear() => _lines.clear();
}
