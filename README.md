# Caisse Boutique

Application Flutter de caisse et de stock pour une petite boutique. Elle fonctionne sans connexion : les ventes sont enregistrées sur le téléphone, puis envoyées quand le réseau revient.

> Projet de démonstration. Le serveur est **simulé** dans l'application : il n'y a pas encore d'API réelle derrière.

## Fonctionnalités

- **Caisse** : choisir des produits, voir le total en FCFA, encaisser. Impossible de vendre plus que le stock.
- **Stock** : ajouter un produit, réapprovisionner, repérer les produits presque épuisés (5 ou moins).
- **Ventes** : historique, avec l'état « Envoyée » ou « En attente ».
- **Mode hors ligne** : l'interrupteur en haut de l'écran simule une coupure de réseau.

## Choix techniques

| Besoin | Choix | Raison |
|---|---|---|
| Vendre sans réseau | Écriture dans SQLite d'abord, envoi ensuite | L'encaissement ne dépend jamais de la connexion |
| Stock toujours juste | Vente et stock dans une même transaction | Tout est enregistré, ou rien |
| Pas de vente en double | Identifiant créé sur le téléphone | Une vente renvoyée est reconnue et ignorée par le serveur |
| Montants exacts | Prix en nombres entiers | Le FCFA n'a pas de centimes, donc aucun arrondi |
| Code testable | Interfaces `ShopStore` et `SyncGateway` | Les règles se testent sans téléphone ni serveur |

Une vente n'est marquée « Envoyée » qu'après confirmation. Si la confirmation se perd, elle repart au prochain envoi et le serveur écarte le doublon.

## Organisation

```
lib/
  domain/   règles métier (produit, panier, vente), sans Flutter
  data/     stockage : SQLite, et une version en mémoire pour les tests
  sync/     envoi des ventes en attente
  ui/       écrans et état partagé
test/       tests des règles, du stockage, de la synchronisation et d'un parcours complet
```

## Installer l'application

Chaque envoi sur `main` lance les tests et construit un APK : onglet **Actions**, dernière exécution, section **Artifacts**, `caisse-boutique-apk`.

## Lancer en local

```bash
flutter create . --platforms=android --project-name caisse_boutique --org tg.odjo
flutter pub get
flutter test
flutter run
```

La première commande génère le dossier `android/`, absent du dépôt.

## Limites connues

- Serveur simulé, à remplacer par une vraie API HTTP.
- Pas d'envoi automatique au retour du réseau : il part à la vente suivante ou avec l'interrupteur.
- Pas de gestion des utilisateurs, ni d'annulation de vente.
- APK signé avec la clé de test, non destiné au Play Store.

## Utilisation de l'IA

Ce projet a été développé avec l'assistance de Claude (Anthropic).
