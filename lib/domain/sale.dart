/// Ligne de vente. Le nom et le prix sont copiés au moment de la vente :
/// un changement de prix ultérieur ne doit pas modifier l'historique.
class SaleLine {
  const SaleLine({
    required this.productId,
    required this.productName,
    required this.unitPriceFcfa,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final int unitPriceFcfa;
  final int quantity;

  int get totalFcfa => unitPriceFcfa * quantity;
}

class Sale {
  Sale({
    required this.id,
    required this.createdAt,
    required List<SaleLine> lines,
    this.synced = false,
  }) : lines = List.unmodifiable(lines);

  /// Identifiant généré sur le téléphone, avant tout échange avec le serveur.
  /// C'est lui qui permet au serveur d'ignorer un doublon.
  final String id;
  final DateTime createdAt;
  final List<SaleLine> lines;
  final bool synced;

  int get totalFcfa => lines.fold(0, (sum, line) => sum + line.totalFcfa);

  Sale asSynced() =>
      Sale(id: id, createdAt: createdAt, lines: lines, synced: true);
}
