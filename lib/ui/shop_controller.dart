import 'package:flutter/foundation.dart';

import '../data/shop_store.dart';
import '../domain/cart.dart';
import '../domain/id_generator.dart';
import '../domain/product.dart';
import '../domain/sale.dart';
import '../domain/shop_exception.dart';
import '../sync/sync_gateway.dart';
import '../sync/sync_service.dart';

/// État partagé par les trois écrans.
class ShopController extends ChangeNotifier {
  ShopController(this._store, this._gateway)
      : _sync = SyncService(_store, _gateway);

  final ShopStore _store;
  final SimulatedSyncGateway _gateway;
  final SyncService _sync;
  final Cart cart = Cart();

  List<Product> products = const [];
  List<Sale> sales = const [];
  bool _checkingOut = false;

  bool get online => _gateway.online;
  bool get checkingOut => _checkingOut;
  int get pendingCount => sales.where((sale) => !sale.synced).length;

  Future<void> load() async {
    products = await _store.products();
    sales = await _store.sales();
    notifyListeners();
  }

  void addToCart(Product product) {
    cart.add(product);
    notifyListeners();
  }

  void removeFromCart(String productId) {
    cart.removeOne(productId);
    notifyListeners();
  }

  /// Enregistre d'abord sur le téléphone, puis tente l'envoi : l'encaissement
  /// ne dépend jamais du réseau.
  Future<void> checkout() async {
    if (cart.isEmpty) throw const InvalidInputException('Le panier est vide');
    // Protège d'un double appui sur « Encaisser ».
    if (_checkingOut) return;
    _checkingOut = true;
    notifyListeners();
    try {
      await _store.recordSale(
        Sale(id: newId(), createdAt: DateTime.now(), lines: cart.lines),
      );
      cart.clear();
    } finally {
      _checkingOut = false;
      await load();
    }
    await syncNow();
  }

  Future<void> addProduct({
    required String name,
    required int priceFcfa,
    required int stock,
  }) async {
    await _store.addProduct(
      Product(id: newId(), name: name, priceFcfa: priceFcfa, stock: stock),
    );
    await load();
  }

  Future<void> addStock(String productId, int quantity) async {
    await _store.addStock(productId, quantity);
    await load();
  }

  Future<bool> syncNow() async {
    final complete = await _sync.sync();
    await load();
    return complete;
  }

  Future<void> setOnline(bool value) async {
    _gateway.online = value;
    notifyListeners();
    if (value) await syncNow();
  }
}
