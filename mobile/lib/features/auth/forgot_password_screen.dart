import 'package:flutter/material.dart';

import '../../core/widgets/todo_screen.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Mot de passe oublié',
      owner: 'M1',
    );
  }
}
