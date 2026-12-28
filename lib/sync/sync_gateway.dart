import '../domain/sale.dart';

/// Le serveur n'a pas confirmé la vente (réseau coupé, délai dépassé...).
class SyncUnavailableException implements Exception {
  const SyncUnavailableException();
}

/// Contrat avec le serveur : recevoir deux fois la même vente (même
/// identifiant) ne doit l'enregistrer qu'une fois.
abstract interface class SyncGateway {
  Future<void> push(Sale sale);
}

/// Serveur simulé, pour la démonstration et les tests. Une vraie version
/// enverrait la vente à une API HTTP en respectant le même contrat.
class SimulatedSyncGateway implements SyncGateway {
  bool online = true;

  /// Simule la panne la plus piégeuse : la vente est bien reçue, mais la
  /// confirmation se perd avant d'atteindre le téléphone.
  bool loseNextConfirmation = false;

  final Map<String, Sale> received = {};

  @override
  Future<void> push(Sale sale) async {
    if (!online) throw const SyncUnavailableException();
    received.putIfAbsent(sale.id, () => sale);
    if (loseNextConfirmation) {
      loseNextConfirmation = false;
      throw const SyncUnavailableException();
    }
  }
}
