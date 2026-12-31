import 'package:flutter/material.dart';

import '../../models/partie.dart';
import '../history/history_service.dart';
import 'badges.dart';

class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key});

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  final Stream<List<Partie>> _parties = HistoryService.instance.watch();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: StreamBuilder<List<Partie>>(
        stream: _parties,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Impossible de charger les badges.'));
          }
          final parties = snapshot.data;
          if (parties == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [for (final badge in allBadges) _card(context, badge, parties)],
          );
        },
      ),
    );
  }

  Widget _card(BuildContext context, GameBadge badge, List<Partie> parties) {
    final unlocked = badge.isUnlocked(parties);
    final value = badge.progress(parties).clamp(0, badge.target);
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: Icon(
          badge.icon,
          size: 36,
          color: unlocked ? colors.primary : colors.outlineVariant,
        ),
        title: Text(badge.nom),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(badge.description),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: value / badge.target),
          ],
        ),
        trailing: unlocked
            ? Icon(Icons.check_circle, color: colors.primary)
            : Text('$value/${badge.target}'),
      ),
    );
  }
}
