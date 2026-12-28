import 'dart:math';

final Random _random = Random.secure();

/// Identifiant aléatoire de 128 bits : deux téléphones hors ligne peuvent en
/// créer chacun de leur côté sans risque réaliste de collision.
String newId() => List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
