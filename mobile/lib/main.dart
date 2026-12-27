import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/routes.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Les e-mails de Firebase (mot de passe oublié) sont envoyés en français.
  await FirebaseAuth.instance.setLanguageCode('fr');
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
      // AuthGate choisit entre la connexion et l'accueil.
      initialRoute: AppRoutes.root,
      routes: AppRoutes.pages,
    );
  }
}
