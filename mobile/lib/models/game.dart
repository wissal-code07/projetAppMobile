/// Jeu renvoyé par GET /games.
class Game {
  const Game({
    required this.id,
    required this.nom,
    required this.points,
    required this.cibles,
  });

  factory Game.fromJson(Map<String, dynamic> json) => Game(
        id: json['id'] as String,
        nom: json['nom'] as String,
        points: json['points'] as int,
        cibles: (json['cibles'] as List<dynamic>)
            .map((c) => GameTarget.fromJson(c as Map<String, dynamic>))
            .toList(),
      );

  final String id;
  final String nom;
  final int points;
  final List<GameTarget> cibles;
}

/// Plante ou objet à retrouver.
class GameTarget {
  const GameTarget({required this.id, required this.nom, required this.image});

  factory GameTarget.fromJson(Map<String, dynamic> json) => GameTarget(
        id: json['id'] as String,
        nom: json['nom'] as String,
        image: json['image'] as String,
      );

  final String id;
  final String nom;
  final String image;
}
