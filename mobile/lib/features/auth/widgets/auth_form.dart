import 'package:flutter/material.dart';

import '../auth_errors.dart';

/// Formulaire commun aux écrans de connexion, d'inscription et de mot de
/// passe oublié : validation, chargement et message d'erreur.
class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    required this.fields,
    this.subtitle,
    this.footer = const [],
  });

  final String title;
  final String? subtitle;
  final String submitLabel;
  final Future<void> Function() onSubmit;
  final List<Widget> fields;
  final List<Widget> footer;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onSubmit();
    } catch (error) {
      debugPrint('Authentification : $error');
      if (mounted) setState(() => _error = authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.subtitle != null) ...[
                  Text(widget.subtitle!, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 24),
                ],
                for (final field in widget.fields) ...[
                  field,
                  const SizedBox(height: 16),
                ],
                if (_error != null) ...[
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: 16),
                ],
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(widget.submitLabel),
                  ),
                ),
                const SizedBox(height: 8),
                ...widget.footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
