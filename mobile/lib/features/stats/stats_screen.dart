import 'package:flutter/material.dart';

import '../../core/widgets/todo_screen.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Statistiques',
      owner: 'M2',
    );
  }
}
