import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'widgets/auth_fields.dart';
import 'widgets/auth_form.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    await AuthService.instance.sendPasswordReset(_email.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Si un compte existe avec cette adresse, un e-mail vient '
          "d'être envoyé. Vérifiez aussi vos spams.",
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Mot de passe oublié',
      subtitle: 'Entrez votre e-mail pour recevoir un lien de réinitialisation.',
      submitLabel: 'Envoyer le lien',
      onSubmit: _send,
      fields: [EmailField(controller: _email)],
    );
  }
}
