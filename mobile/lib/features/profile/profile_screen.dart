import 'package:flutter/material.dart';

import '../../core/widgets/todo_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Profil',
      owner: 'M1',
    );
  }
}
