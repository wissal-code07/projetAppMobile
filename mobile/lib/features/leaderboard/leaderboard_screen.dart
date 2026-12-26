import 'package:flutter/material.dart';

import '../../core/widgets/todo_screen.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Classement',
      owner: 'M6',
    );
  }
}
