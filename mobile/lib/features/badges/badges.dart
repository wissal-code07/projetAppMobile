import 'package:flutter/material.dart';

import '../../models/partie.dart';

/// Un badge et la façon de le mériter. Responsable : M6.
///
/// Les badges sont calculés à partir de l'historique : rien à enregistrer dans
/// Firestore, et personne ne peut s'en attribuer un.
class GameBadge {
  const GameBadge({
    required this.id,
    required this.nom,
    required this.description,
    required this.icon,
    required this.target,
    required this.progress,
  });

  final String id;
  final String nom;
  final String description;
  final IconData icon;

  /// Valeur à atteindre.
  final int target;

  /// Valeur actuelle, calculée à partir des parties.
  final int Function(List<Partie>) progress;

  bool isUnlocked(List<Partie> parties) => progress(parties) >= target;
}

int _total(List<Partie> p) => p.fold(0, (sum, partie) => sum + partie.score);

int _best(List<Partie> p) =>
    p.fold(0, (best, partie) => partie.score > best ? partie.score : best);

/// Pour ajouter un badge, il suffit d'ajouter une entrée à cette liste.
final List<GameBadge> allBadges = [
  GameBadge(
    id: 'debut',
    nom: 'Premier pas',
    description: 'Terminer une partie',
    icon: Icons.flag,
    target: 1,
    progress: (p) => p.length,
  ),
  GameBadge(
    id: 'habitue',
    nom: 'Habitué',
    description: 'Terminer 5 parties',
    icon: Icons.repeat,
    target: 5,
    progress: (p) => p.length,
  ),
  GameBadge(
    id: 'explorateur',
    nom: 'Explorateur',
    description: 'Jouer à 2 jeux différents',
    icon: Icons.explore,
    target: 2,
    progress: (p) => p.map((partie) => partie.jeu).toSet().length,
  ),
  GameBadge(
    id: 'cent',
    nom: 'Centurion',
    description: 'Cumuler 100 points',
    icon: Icons.stars,
    target: 100,
    progress: _total,
  ),
  GameBadge(
    id: 'tresor',
    nom: 'Maître du trésor',
    description: 'Gagner toutes les salles d\'une partie (100 points)',
    icon: Icons.diamond,
    target: 100,
    progress: _best,
  ),
];
