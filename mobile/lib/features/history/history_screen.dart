import 'package:flutter/material.dart';

import '../../models/partie.dart';
import 'history_service.dart';

/// Historique des parties : jeu, date, tentatives et score.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Créé une seule fois, pour ne pas se réabonner à chaque reconstruction.
  final Stream<List<Partie>> _parties = HistoryService.instance.watch();

  static String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} à ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: StreamBuilder<List<Partie>>(
        stream: _parties,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Impossible de charger l\'historique.'));
          }
          final parties = snapshot.data;
          if (parties == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (parties.isEmpty) {
            return const Center(child: Text('Aucune partie pour le moment.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: parties.length,
            itemBuilder: (context, i) => _card(context, parties[i]),
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, Partie p) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(p.jeu == 'riddle' ? Icons.quiz_outlined : Icons.palette_outlined),
        ),
        title: Text(HistoryService.gameName(p.jeu)),
        subtitle: Text('${_formatDate(p.date)}\nTentatives : ${p.tentatives}'),
        isThreeLine: true,
        trailing: Text(
          '${p.score} pts',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
