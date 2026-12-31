import 'package:flutter/material.dart';

import 'leaderboard_service.dart';

/// Classement général, mis à jour en direct.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final Stream<List<LeaderboardEntry>> _entries = LeaderboardService.instance.watch();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final me = LeaderboardService.instance.currentUid;
    return Scaffold(
      appBar: AppBar(title: const Text('Classement')),
      body: StreamBuilder<List<LeaderboardEntry>>(
        stream: _entries,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Impossible de charger le classement.'));
          }
          final entries = snapshot.data;
          if (entries == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (entries.isEmpty) {
            return const Center(child: Text('Aucun joueur classé pour le moment.'));
          }
          return ListView.builder(
            itemCount: entries.length,
            itemBuilder: (context, i) {
              final entry = entries[i];
              final rang = LeaderboardService.standingOf(entries, entry.uid).rang;
              return ListTile(
                selected: entry.uid == me,
                selectedTileColor: colors.primaryContainer,
                leading: CircleAvatar(child: Text('$rang')),
                title: Text(entry.uid == me ? '${entry.nom} (vous)' : entry.nom),
                trailing: Text('${entry.points} pts'),
              );
            },
          );
        },
      ),
    );
  }
}
