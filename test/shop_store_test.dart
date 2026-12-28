import 'package:caisse_boutique/data/memory_shop_store.dart';
import 'package:caisse_boutique/data/shop_store.dart';
import 'package:caisse_boutique/data/sqflite_shop_store.dart';
import 'package:caisse_boutique/domain/product.dart';
import 'package:caisse_boutique/domain/sale.dart';
import 'package:caisse_boutique/domain/shop_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

SaleLine line(String id, int quantity) => SaleLine(
      productId: id,
      productName: id,
      unitPriceFcfa: 100,
      quantity: quantity,
    );

Sale sale(String id, List<SaleLine> lines) =>
    Sale(id: id, createdAt: DateTime(2026, 12, 28), lines: lines);

/// Les mêmes règles sont vérifiées sur les deux stockages : la version en
/// mémoire utilisée ailleurs dans les tests se comporte donc comme SQLite.
void main() {
  sqfliteFfiInit();

  final stores = <String, Future<ShopStore> Function()>{
    'mémoire': () async => MemoryShopStore(),
    'SQLite': () => SqfliteShopStore.open(
          factory: databaseFactoryFfi,
          path: inMemoryDatabasePath,
        ),
  };

  stores.forEach((name, open) {
    group('stockage $name', () {
      late ShopStore store;

      setUp(() async {
        store = await open();
        await store.addProduct(
          Product(id: 'riz', name: 'Riz', priceFcfa: 100, stock: 10),
        );
        await store.addProduct(
          Product(id: 'huile', name: 'Huile', priceFcfa: 100, stock: 1),
        );
      });

      Future<Map<String, int>> stocks() async => {
            for (final product in await store.products())
              product.id: product.stock,
          };

      test('une vente décrémente le stock et reste à envoyer', () async {
        await store.recordSale(sale('v1', [line('riz', 3), line('huile', 1)]));
        final stock = await stocks();
        expect(stock['riz'], 7);
        expect(stock['huile'], 0);
        final pending = await store.pendingSales();
        expect(pending.single.totalFcfa, 400);
      });

      test('stock insuffisant : rien n\'est enregistré', () async {
        await expectLater(
          store.recordSale(sale('v1', [line('riz', 3), line('huile', 2)])),
          throwsA(isA<InsufficientStockException>()),
        );
        expect((await stocks())['riz'], 10);
        expect((await store.sales()).length, 0);
      });

      test('une vente envoyée quitte la file mais reste visible', () async {
        await store.recordSale(sale('v1', [line('riz', 1)]));
        await store.recordSale(sale('v2', [line('riz', 1)]));
        await store.markSynced('v1');
        expect((await store.pendingSales()).single.id, 'v2');
        expect((await store.sales()).map((s) => s.id).join(','), 'v2,v1');
      });

      test('deux produits ne peuvent pas porter le même nom', () async {
        await expectLater(
          store.addProduct(
            Product(id: 'autre', name: 'RIZ', priceFcfa: 100, stock: 1),
          ),
          throwsA(isA<DuplicateProductException>()),
        );
      });

      test('le réapprovisionnement augmente le stock', () async {
        await store.addStock('huile', 5);
        expect((await stocks())['huile'], 6);
        await expectLater(
          store.addStock('huile', 0),
          throwsA(isA<InvalidInputException>()),
        );
      });
    });
  });
}
