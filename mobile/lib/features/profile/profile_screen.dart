import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../auth/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Stream<AppUser?> _profile = AuthService.instance.watchProfile();

  Future<void> _signOut() async {
    await AuthService.instance.signOut();
    // Retour à AuthGate, qui affiche la connexion.
    if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          StreamBuilder<AppUser?>(
            stream: _profile,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text('Impossible de charger le profil.');
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final user = snapshot.data;
              if (user == null) return const Text('Profil introuvable.');
              return _details(context, user);
            },
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }

  Widget _details(BuildContext context, AppUser user) {
    return Column(
      children: [
        const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
        const SizedBox(height: 16),
        Text(
          user.nomComplet,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.badge_outlined),
          title: const Text('Nom'),
          subtitle: Text(user.nom),
        ),
        ListTile(
          leading: const Icon(Icons.person_outline),
          title: const Text('Prénom'),
          subtitle: Text(user.prenom),
        ),
        ListTile(
          leading: const Icon(Icons.email_outlined),
          title: const Text('E-mail'),
          subtitle: Text(user.email),
        ),
      ],
    );
  }
}
