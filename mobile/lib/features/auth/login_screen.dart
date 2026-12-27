import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'auth_service.dart';
import 'validators.dart';
import 'widgets/auth_fields.dart';
import 'widgets/auth_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Après la connexion, AuthGate affiche l'accueil tout seul.
  Future<void> _signIn() => AuthService.instance.signIn(
        email: _email.text.trim(),
        password: _password.text,
      );

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Connexion',
      submitLabel: 'Se connecter',
      onSubmit: _signIn,
      fields: [
        EmailField(controller: _email),
        PasswordField(controller: _password, validator: Validators.required),
      ],
      footer: [
        TextButton(
          onPressed: () =>
              Navigator.pushNamed(context, AppRoutes.forgotPassword),
          child: const Text('Mot de passe oublié ?'),
        ),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
          child: const Text('Créer un compte'),
        ),
      ],
    );
  }
}
