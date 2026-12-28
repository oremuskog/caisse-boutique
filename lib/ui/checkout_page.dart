import 'package:material_ui/material_ui.dart';

import '../domain/formatting.dart';
import '../domain/product.dart';
import 'feedback.dart';
import 'shop_controller.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.controller});

  final ShopController controller;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    if (controller.products.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Ajoutez vos produits dans l\'onglet Stock pour commencer à vendre.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final query = _query.trim().toLowerCase();
    final visible = controller.products
        .where((product) => product.name.toLowerCase().contains(query))
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Rechercher un produit',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('Aucun produit trouvé'))
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) =>
                      _ProductRow(controller, visible[index]),
                ),
        ),
        _CheckoutBar(controller),
      ],
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow(this.controller, this.product);

  final ShopController controller;
  final Product product;

  @override
  Widget build(BuildContext context) {
    final quantity = controller.cart.quantityOf(product.id);
    final canAdd = quantity < product.stock;
    return ListTile(
      title: Text(product.name),
      subtitle: Text(
        product.stock == 0
            ? '${formatFcfa(product.priceFcfa)} · Rupture'
            : '${formatFcfa(product.priceFcfa)} · Stock : ${product.stock}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Retirer ${product.name}',
            iconSize: 32,
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: quantity == 0
                ? null
                : () => controller.removeFromCart(product.id),
          ),
          SizedBox(
            width: 32,
            child: Text('$quantity', textAlign: TextAlign.center),
          ),
          IconButton(
            tooltip: 'Ajouter ${product.name}',
            iconSize: 32,
            icon: const Icon(Icons.add_circle),
            onPressed: canAdd ? () => controller.addToCart(product) : null,
          ),
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar(this.controller);

  final ShopController controller;

  Future<void> _checkout(BuildContext context) async {
    final total = controller.cart.totalFcfa;
    final done = await runAction(context, controller.checkout);
    if (done && context.mounted) {
      showMessage(context, 'Vente enregistrée : ${formatFcfa(total)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !controller.cart.isEmpty && !controller.checkingOut;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: FilledButton(
          onPressed: enabled ? () => _checkout(context) : null,
          child: Text('Encaisser ${formatFcfa(controller.cart.totalFcfa)}'),
        ),
      ),
    );
  }
}
