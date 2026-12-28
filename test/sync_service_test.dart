import 'package:caisse_boutique/data/memory_shop_store.dart';
import 'package:caisse_boutique/domain/product.dart';
import 'package:caisse_boutique/domain/sale.dart';
import 'package:caisse_boutique/sync/sync_gateway.dart';
import 'package:caisse_boutique/sync/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryShopStore store;
  late SimulatedSyncGateway gateway;
  late SyncService service;

  Future<void> sell(String id) => store.recordSale(
        Sale(
          id: id,
          createdAt: DateTime(2026, 12, 28),
          lines: const [
            SaleLine(
              productId: 'riz',
              productName: 'Riz',
              unitPriceFcfa: 100,
              quantity: 1,
            ),
          ],
        ),
      );

  setUp(() async {
    store = MemoryShopStore();
    gateway = SimulatedSyncGateway();
    service = SyncService(store, gateway);
    await store.addProduct(
      Product(id: 'riz', name: 'Riz', priceFcfa: 100, stock: 50),
    );
  });

  test('hors ligne, les ventes attendent puis partent dans l\'ordre', () async {
    gateway.online = false;
    await sell('v1');
    await sell('v2');
    expect(await service.sync(), false);
    expect((await store.pendingSales()).length, 2);

    gateway.online = true;
    expect(await service.sync(), true);
    expect(gateway.received.keys.join(','), 'v1,v2');
    expect((await store.pendingSales()).length, 0);
  });

  test('confirmation perdue : la vente repart sans créer de doublon', () async {
    await sell('v1');
    gateway.loseNextConfirmation = true;
    expect(await service.sync(), false);
    expect((await store.pendingSales()).length, 1);

    expect(await service.sync(), true);
    expect(gateway.received.length, 1);
    expect((await store.pendingSales()).length, 0);
  });

  test('deux appels simultanés partagent la même synchronisation', () async {
    await sell('v1');
    final results = await Future.wait([service.sync(), service.sync()]);
    expect(results.every((complete) => complete), true);
    expect(gateway.received.length, 1);
  });
}
