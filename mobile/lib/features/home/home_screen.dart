import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/widgets/todo_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Accueil',
      owner: 'M2',
      links: {
        'Jeux': AppRoutes.games,
        'Classement': AppRoutes.leaderboard,
        'Historique': AppRoutes.history,
        'Statistiques': AppRoutes.stats,
        'Badges': AppRoutes.badges,
        'Profil': AppRoutes.profile,
      },
    );
  }
}
