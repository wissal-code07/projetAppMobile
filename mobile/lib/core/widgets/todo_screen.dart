import 'package:flutter/material.dart';

/// Écran provisoire : chaque membre remplace le sien par le vrai écran.
class TodoScreen extends StatelessWidget {
  const TodoScreen({
    super.key,
    required this.title,
    required this.owner,
    this.links = const {},
  });

  final String title;
  final String owner;

  /// Texte du bouton et route à ouvrir.
  final Map<String, String> links;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('À faire par $owner', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          for (final link in links.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FilledButton(
                onPressed: () => Navigator.pushNamed(context, link.value),
                child: Text(link.key),
              ),
            ),
        ],
      ),
    );
  }
}
