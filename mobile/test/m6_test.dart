import 'package:flutter_test/flutter_test.dart';
import 'package:projet_mobile/features/badges/badges.dart';
import 'package:projet_mobile/features/history/history_service.dart';
import 'package:projet_mobile/features/leaderboard/leaderboard_service.dart';
import 'package:projet_mobile/features/notifications/local_notification_service.dart';
import 'package:projet_mobile/models/partie.dart';

Partie partie(String jeu, int score, [int jour = 1]) => Partie(
      jeu: jeu,
      date: DateTime(2026, 12, jour),
      tentatives: 1,
      score: score,
    );

Set<String> unlocked(List<Partie> parties) => {
      for (final b in allBadges)
        if (b.isUnlocked(parties)) b.id,
    };

void main() {
  test('historique : la plus récente en premier', () {
    final sorted = HistoryService.sortByDate(
        [partie('color', 0, 1), partie('riddle', 0, 3), partie('color', 0, 2)]);
    expect(sorted.map((p) => p.date.day), [3, 2, 1]);
  });

  test('classement : ex æquo et joueur sans points', () {
    const entries = [
      LeaderboardEntry(uid: 'a', nom: 'A', points: 50),
      LeaderboardEntry(uid: 'b', nom: 'B', points: 30),
      LeaderboardEntry(uid: 'c', nom: 'C', points: 30),
    ];
    expect(LeaderboardService.standingOf(entries, 'b').rang, 2);
    expect(LeaderboardService.standingOf(entries, 'c').rang, 2);
    expect(LeaderboardService.standingOf(entries, 'x').rang, 4);
    expect(LeaderboardService.standingOf(entries, 'x').points, 0);
  });

  test('badges', () {
    expect(unlocked([]), isEmpty);
    expect(unlocked([partie('color', 10)]), {'debut'});
    expect(unlocked([partie('color', 100), partie('riddle', 0)]),
        {'debut', 'explorateur', 'cent', 'tresor'});
  });

  test('notification de début de partie', () {
    const started = LocalNotificationService.gameJustStarted;
    expect(started('attente', 'manche'), isTrue);
    expect(started('porte', 'manche'), isFalse);
    expect(started(null, 'manche'), isFalse);
  });
}
