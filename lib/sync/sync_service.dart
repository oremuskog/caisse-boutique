import '../data/shop_store.dart';
import 'sync_gateway.dart';

/// Envoie les ventes en attente, dans l'ordre. Une vente n'est marquée
/// « envoyée » qu'après confirmation : au pire elle part deux fois, et le
/// serveur écarte le doublon grâce à son identifiant.
class SyncService {
  SyncService(this._store, this._gateway);

  final ShopStore _store;
  final SyncGateway _gateway;
  Future<bool>? _running;

  /// Renvoie `true` si tout est parti. Un appel pendant une synchronisation
  /// attend celle en cours au lieu d'en lancer une deuxième.
  Future<bool> sync() =>
      _running ??= _sendPending().whenComplete(() => _running = null);

  Future<bool> _sendPending() async {
    // On relit la liste à chaque tour : une vente a pu être ajoutée entre-temps.
    while (true) {
      final pending = await _store.pendingSales();
      if (pending.isEmpty) return true;
      for (final sale in pending) {
        try {
          await _gateway.push(sale);
        } on SyncUnavailableException {
          return false;
        }
        await _store.markSynced(sale.id);
      }
    }
  }
}
