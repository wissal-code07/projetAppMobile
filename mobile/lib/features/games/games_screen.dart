import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/widgets/todo_screen.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Jeux',
      owner: 'M2',
      links: {
        'Jeu des plantes': AppRoutes.plantGame,
        'Jeu des objets': AppRoutes.objectGame,
      },
    );
  }
}
