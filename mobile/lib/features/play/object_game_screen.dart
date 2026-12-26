import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/widgets/todo_screen.dart';

class ObjectGameScreen extends StatelessWidget {
  const ObjectGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Jeu des objets',
      owner: 'M3',
      links: {
        'Prendre une photo': AppRoutes.camera,
      },
    );
  }
}
