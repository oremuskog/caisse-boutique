import 'package:caisse_boutique/data/memory_shop_store.dart';
import 'package:caisse_boutique/domain/product.dart';
import 'package:caisse_boutique/main.dart';
import 'package:caisse_boutique/sync/sync_gateway.dart';
import 'package:caisse_boutique/ui/shop_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('vendre hors ligne puis synchroniser', (tester) async {
    final store = MemoryShopStore();
    await store.addProduct(
      Product(id: 'riz', name: 'Riz', priceFcfa: 4500, stock: 3),
    );
    final controller = ShopController(store, SimulatedSyncGateway());
    await controller.load();
    await tester.pumpWidget(ShopApp(controller: controller));

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Hors ligne'), findsOneWidget);

    await tester.tap(find.byTooltip('Ajouter Riz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Encaisser 4 500 FCFA'));
    await tester.pumpAndSettle();
    expect(find.text('4 500 FCFA · Stock : 2'), findsOneWidget);
    expect(
      find.text('1 vente gardée sur le téléphone, à envoyer'),
      findsOneWidget,
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(
      find.text('1 vente gardée sur le téléphone, à envoyer'),
      findsNothing,
    );
  });
}
