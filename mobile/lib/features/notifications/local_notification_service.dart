import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../badges/badges.dart';
import '../history/history_service.dart';
import 'notification_service.dart';

/// Notifications locales (affichées par le téléphone, sans serveur).
///
/// Elles fonctionnent tant que l'application est ouverte ou en arrière-plan,
/// pas lorsqu'elle est fermée.
class LocalNotificationService implements NotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _parties;
  bool _ready = false;
  int _nextId = 0;

  /// À appeler une fois au démarrage : prépare les notifications puis surveille
  /// les parties du joueur connecté.
  Future<void> start() async {
    try {
      await init();
    } catch (e) {
      // Une notification en panne ne doit jamais bloquer l'application.
      debugPrint('Notifications indisponibles : $e');
      return;
    }
    FirebaseAuth.instance.authStateChanges().listen(_watch);
  }

  @override
  Future<void> init() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  @override
  Future<void> show({required String title, required String body}) async {
    if (!_ready) return;
    await _plugin.show(
      id: _nextId++,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'jeux',
          'Jeux',
          channelDescription: 'Parties et badges',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  /// Pour l'écran de salle d'attente : à appeler quand la partie démarre.
  Future<void> gameStarting() =>
      show(title: 'La partie commence', body: 'Préparez votre caméra !');

  Future<void> _watch(User? user) async {
    await _parties?.cancel();
    _parties = null;
    if (user == null || !_ready) return;
    // Android 13 et plus : l'utilisateur doit accepter.
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    Set<String>? seen; // parties déjà connues
    var badges = <String>{}; // badges déjà obtenus
    _parties = HistoryService.instance
        .query(user.uid)
        .snapshots(includeMetadataChanges: true)
        .listen((snapshot) {
      // Le cache peut être incomplet : on attend la réponse du serveur, sinon
      // d'anciennes parties seraient annoncées comme nouvelles.
      if (snapshot.metadata.isFromCache) return;
      final parties = [
        for (final doc in snapshot.docs) HistoryService.fromMap(doc.data()),
      ];
      final ids = {for (final doc in snapshot.docs) doc.id};
      final unlocked = {
        for (final badge in allBadges)
          if (badge.isUnlocked(parties)) badge.id,
      };
      if (seen != null) {
        for (final doc in snapshot.docs.where((d) => !seen!.contains(d.id))) {
          final partie = HistoryService.fromMap(doc.data());
          show(
            title: 'Partie terminée',
            body: '${HistoryService.gameName(partie.jeu)} : ${partie.score} points',
          );
        }
        for (final badge in allBadges) {
          if (unlocked.contains(badge.id) && !badges.contains(badge.id)) {
            show(title: 'Nouveau badge : ${badge.nom}', body: badge.description);
          }
        }
      }
      seen = ids;
      badges = unlocked;
    }, onError: (Object e) => debugPrint('Notifications : $e'));
  }
}
