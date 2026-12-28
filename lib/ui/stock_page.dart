import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/formatting.dart';
import '../domain/product.dart';
import 'feedback.dart';
import 'shop_controller.dart';

class StockPage extends StatelessWidget {
  const StockPage({super.key, required this.controller});

  final ShopController controller;

  static const _lowStockThreshold = 5;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Column(
      children: [
        Expanded(
          child: controller.products.isEmpty
              ? const Center(child: Text('Aucun produit pour le moment.'))
              : ListView.builder(
                  itemCount: controller.products.length,
                  itemBuilder: (context, index) {
                    final product = controller.products[index];
                    final low = product.stock <= _lowStockThreshold;
                    return ListTile(
                      title: Text(product.name),
                      subtitle: Text(
                        low
                            ? 'Stock : ${product.stock} · À réapprovisionner'
                            : 'Stock : ${product.stock}',
                        style: low ? TextStyle(color: errorColor) : null,
                      ),
                      trailing: TextButton(
                        onPressed: () => _openRestock(context, product),
                        child: const Text('Réapprovisionner'),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton.icon(
              onPressed: () => _openNewProduct(context),
              icon: const Icon(Icons.add),
              label: const Text('Nouveau produit'),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openNewProduct(BuildContext context) => showDialog<void>(
        context: context,
        builder: (_) => _FormDialog(
          title: 'Nouveau produit',
          fields: const [
            _Field('Nom', numeric: false),
            _Field('Prix (FCFA)'),
            _Field('Quantité en stock'),
          ],
          onSubmit: (values) => controller.addProduct(
            name: values[0],
            priceFcfa: int.parse(values[1]),
            stock: int.parse(values[2]),
          ),
        ),
      );

  Future<void> _openRestock(BuildContext context, Product product) =>
      showDialog<void>(
        context: context,
        builder: (_) => _FormDialog(
          title: '${product.name} (${formatFcfa(product.priceFcfa)})',
          fields: const [_Field('Quantité reçue')],
          onSubmit: (values) =>
              controller.addStock(product.id, int.parse(values[0])),
        ),
      );
}

class _Field {
  const _Field(this.label, {this.numeric = true});

  final String label;
  final bool numeric;
}

class _FormDialog extends StatefulWidget {
  const _FormDialog({
    required this.title,
    required this.fields,
    required this.onSubmit,
  });

  final String title;
  final List<_Field> fields;
  final Future<void> Function(List<String> values) onSubmit;

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _inputs = [
    for (final _ in widget.fields) TextEditingController(),
  ];
  bool _saving = false;

  @override
  void dispose() {
    for (final input in _inputs) {
      input.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final done = await runAction(
      context,
      () => widget.onSubmit([for (final input in _inputs) input.text.trim()]),
    );
    if (!mounted) return;
    if (done) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.fields.length; i++)
                TextFormField(
                  controller: _inputs[i],
                  autofocus: i == 0,
                  decoration:
                      InputDecoration(labelText: widget.fields[i].label),
                  keyboardType: widget.fields[i].numeric
                      ? TextInputType.number
                      : TextInputType.text,
                  inputFormatters: widget.fields[i].numeric
                      ? [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9),
                        ]
                      : null,
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? 'Champ obligatoire' : null,
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
