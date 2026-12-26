import 'package:flutter/material.dart';

import 'core/routes.dart';
import 'core/theme/app_theme.dart';

void main() {
  // TODO(M1) : initialiser Firebase ici, après `flutterfire configure`.
  runApp(const ProjetApp());
}

class ProjetApp extends StatelessWidget {
  const ProjetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Projet Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // TODO(M1) : ouvrir AppRoutes.home si l'utilisateur est déjà connecté.
      initialRoute: AppRoutes.login,
      routes: AppRoutes.pages,
    );
  }
}
