import 'package:material_ui/material_ui.dart';

import '../domain/formatting.dart';
import 'shop_controller.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key, required this.controller});

  final ShopController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.sales.isEmpty) {
      return const Center(child: Text('Aucune vente pour le moment.'));
    }
    return ListView.builder(
      itemCount: controller.sales.length,
      itemBuilder: (context, index) {
        final sale = controller.sales[index];
        return ListTile(
          leading: Icon(sale.synced ? Icons.cloud_done : Icons.cloud_off),
          title: Text(formatFcfa(sale.totalFcfa)),
          subtitle: Text(
            [
              formatDateTime(sale.createdAt),
              for (final line in sale.lines)
                '${line.quantity} × ${line.productName}',
            ].join('\n'),
          ),
          trailing: Text(sale.synced ? 'Envoyée' : 'En attente'),
        );
      },
    );
  }
}
