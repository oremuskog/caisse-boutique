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

  testWidgets('rechercher un produit sans tenir compte des majuscules', (
    tester,
  ) async {
    final store = MemoryShopStore();
    await store.addProduct(
      Product(id: 'riz', name: 'Riz', priceFcfa: 4500, stock: 3),
    );
    await store.addProduct(
      Product(id: 'sucre', name: 'Sucre', priceFcfa: 800, stock: 3),
    );
    final controller = ShopController(store, SimulatedSyncGateway());
    await controller.load();
    await tester.pumpWidget(ShopApp(controller: controller));
    expect(find.text('Riz'), findsOneWidget);
    expect(find.text('Sucre'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'RI');
    await tester.pumpAndSettle();
    expect(find.text('Riz'), findsOneWidget);
    expect(find.text('Sucre'), findsNothing);
    expect(find.text('Aucun produit trouvé'), findsNothing);

    await tester.tap(find.byTooltip('Ajouter Riz'));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun produit trouvé'), findsOneWidget);
    expect(find.text('Riz'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Sucre'), findsOneWidget);
    expect(find.text('Encaisser 4 500 FCFA'), findsOneWidget);
  });
}
