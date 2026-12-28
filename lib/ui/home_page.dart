import 'package:material_ui/material_ui.dart';

import 'checkout_page.dart';
import 'sales_page.dart';
import 'shop_controller.dart';
import 'stock_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller});

  final ShopController controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('Caisse Boutique'),
          actions: [
            Text(controller.online ? 'En ligne' : 'Hors ligne'),
            Switch(value: controller.online, onChanged: controller.setOnline),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            if (controller.pendingCount > 0)
              _PendingBanner(count: controller.pendingCount),
            Expanded(
              child: switch (_tab) {
                0 => CheckoutPage(controller: controller),
                1 => StockPage(controller: controller),
                _ => SalesPage(controller: controller),
              },
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.point_of_sale),
              label: 'Caisse',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2),
              label: 'Stock',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long),
              label: 'Ventes',
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.tertiaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        count == 1
            ? '1 vente gardée sur le téléphone, à envoyer'
            : '$count ventes gardées sur le téléphone, à envoyer',
        style: TextStyle(color: colors.onTertiaryContainer),
      ),
    );
  }
}
