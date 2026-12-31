import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/partie.dart';

/// Lecture de l'historique (collection `parties`). Responsable : M6.
///
/// L'application ne fait que lire : c'est le backend (M4) qui écrit les parties.
class HistoryService {
  HistoryService._();

  static final HistoryService instance = HistoryService._();

  /// `flutter run --dart-define=DEMO=true` affiche des données fictives.
  static const bool demo = bool.fromEnvironment('DEMO');

  /// Requête sur les parties d'un joueur. Les règles Firestore n'autorisent
  /// que la lecture de ses propres parties : le filtre `uid` est obligatoire.
  Query<Map<String, dynamic>> query(String uid) => FirebaseFirestore.instance
      .collection('parties')
      .where('uid', isEqualTo: uid);

  /// Parties du joueur connecté, la plus récente en premier.
  Stream<List<Partie>> watch() {
    if (demo) return Stream.value(demoParties);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return query(uid)
        .snapshots()
        .map((s) => sortByDate(s.docs.map((d) => fromMap(d.data()))));
  }

  static Partie fromMap(Map<String, dynamic> data) {
    final date = data['date'];
    return Partie(
      jeu: data['jeu'] as String? ?? '',
      date: date is Timestamp ? date.toDate() : DateTime.now(),
      tentatives: (data['tentatives'] as num?)?.toInt() ?? 0,
      score: (data['score'] as num?)?.toInt() ?? 0,
    );
  }

  /// Tri fait sur le téléphone : `where` + `orderBy` demanderait un index
  /// composite à créer dans la console Firebase.
  static List<Partie> sortByDate(Iterable<Partie> parties) =>
      parties.toList()..sort((a, b) => b.date.compareTo(a.date));

  static String gameName(String jeu) => switch (jeu) {
        'color' => 'Color Hunt',
        'riddle' => 'Riddle Hunt',
        'plantes' => 'Jeu des plantes',
        'objets' => 'Jeu des objets',
        _ => jeu,
      };

  static final List<Partie> demoParties = [
    Partie(jeu: 'color', date: DateTime(2026, 12, 30, 21, 5), tentatives: 7, score: 45),
    Partie(jeu: 'riddle', date: DateTime(2026, 12, 29, 18, 40), tentatives: 5, score: 100),
    Partie(jeu: 'color', date: DateTime(2026, 12, 28, 14, 12), tentatives: 3, score: 0),
  ];
}
