import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../history/history_service.dart';

/// Ligne du classement général (document `classement/{uid}`).
class LeaderboardEntry {
  const LeaderboardEntry({required this.uid, required this.nom, required this.points});

  final String uid;
  final String nom;
  final int points;
}

/// Points et rang d'un joueur.
class Standing {
  const Standing({required this.points, required this.rang});

  final int points;
  final int rang;
}

/// Classement général. Responsable : M6.
///
/// Il s'actualise tout seul : le backend ajoute les points à la fin de chaque
/// partie et Firestore prévient les téléphones abonnés.
class LeaderboardService {
  LeaderboardService._();

  static final LeaderboardService instance = LeaderboardService._();

  String? get currentUid => HistoryService.demo
      ? 'moi'
      : FirebaseAuth.instance.currentUser?.uid;

  /// Tous les joueurs, du meilleur au moins bon.
  Stream<List<LeaderboardEntry>> watch() {
    if (HistoryService.demo) return Stream.value(_demo);
    return FirebaseFirestore.instance
        .collection('classement')
        .orderBy('points', descending: true)
        .snapshots()
        .map((s) => [
              for (final doc in s.docs)
                LeaderboardEntry(
                  uid: doc.id,
                  nom: doc.data()['nomComplet'] as String? ?? 'Joueur',
                  points: (doc.data()['points'] as num?)?.toInt() ?? 0,
                ),
            ]);
  }

  /// Points et rang du joueur connecté. Pour l'écran d'accueil (M2).
  Stream<Standing> watchStanding() =>
      watch().map((entries) => standingOf(entries, currentUid));

  /// Rang = 1 + nombre de joueurs qui ont strictement plus de points.
  /// Les ex æquo ont donc le même rang. Sans document, on a 0 point.
  static Standing standingOf(List<LeaderboardEntry> entries, String? uid) {
    var points = 0;
    for (final e in entries) {
      if (e.uid == uid) points = e.points;
    }
    final better = entries.where((e) => e.points > points).length;
    return Standing(points: points, rang: better + 1);
  }

  static const List<LeaderboardEntry> _demo = [
    LeaderboardEntry(uid: 'a', nom: 'Joueur A', points: 210),
    LeaderboardEntry(uid: 'moi', nom: 'Moi', points: 145),
    LeaderboardEntry(uid: 'b', nom: 'Joueur B', points: 145),
    LeaderboardEntry(uid: 'c', nom: 'Joueur C', points: 60),
  ];
}
