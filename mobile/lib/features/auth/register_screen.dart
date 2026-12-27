import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'validators.dart';
import 'widgets/auth_fields.dart';
import 'widgets/auth_form.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    await AuthService.instance.signUp(
      nom: _nom.text.trim(),
      prenom: _prenom.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    );
    // L'utilisateur est connecté : retour à AuthGate, qui affiche l'accueil.
    if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Inscription',
      submitLabel: 'Créer mon compte',
      onSubmit: _signUp,
      fields: [
        _nameField(_nom, 'Nom'),
        _nameField(_prenom, 'Prénom'),
        EmailField(controller: _email),
        PasswordField(
          controller: _password,
          validator: Validators.newPassword,
        ),
        PasswordField(
          controller: _confirmation,
          label: 'Confirmer le mot de passe',
          validator: (value) => value == _password.text
              ? null
              : 'Les mots de passe sont différents',
        ),
      ],
    );
  }

  Widget _nameField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.person_outline),
        border: const OutlineInputBorder(),
      ),
      validator: Validators.required,
    );
  }
}
