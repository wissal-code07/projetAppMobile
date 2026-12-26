import 'package:flutter/material.dart';

import '../../core/routes.dart';
import '../../core/widgets/todo_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TodoScreen(
      title: 'Connexion',
      owner: 'M1',
      links: {
        'Créer un compte': AppRoutes.register,
        'Mot de passe oublié': AppRoutes.forgotPassword,
        "Aller à l'accueil (provisoire)": AppRoutes.home,
      },
    );
  }
}
