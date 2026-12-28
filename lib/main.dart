import 'package:material_ui/material_ui.dart';

import 'data/sqflite_shop_store.dart';
import 'sync/sync_gateway.dart';
import 'ui/home_page.dart';
import 'ui/shop_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await SqfliteShopStore.open();
  final controller = ShopController(store, SimulatedSyncGateway());
  await controller.load();
  runApp(ShopApp(controller: controller));
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key, required this.controller});

  final ShopController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caisse Boutique',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
      ),
      home: HomePage(controller: controller),
    );
  }
}
