import 'package:material_ui/material_ui.dart';

import '../domain/shop_exception.dart';

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Exécute une action et affiche l'erreur métier éventuelle.
/// Renvoie `true` si l'action a réussi.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } on ShopException catch (error) {
    if (context.mounted) showMessage(context, error.message);
    return false;
  }
}
