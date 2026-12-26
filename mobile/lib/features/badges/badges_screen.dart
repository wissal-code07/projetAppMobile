import 'package:flutter/material.dart';

import '../../core/widgets/todo_screen.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Badges',
      owner: 'M6',
    );
  }
}
