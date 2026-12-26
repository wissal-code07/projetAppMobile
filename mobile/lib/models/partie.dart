/// Document parties/{id}, affiché dans l'historique.
class Partie {
  const Partie({
    required this.jeu,
    required this.date,
    required this.tentatives,
    required this.score,
  });

  final String jeu;
  final DateTime date;
  final int tentatives;
  final int score;
}
