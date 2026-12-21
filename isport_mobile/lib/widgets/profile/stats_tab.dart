import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../models/profile_stats.dart';
import '../../services/profile_service.dart';
import '../common/alert_banner.dart';

/// Onglet "Statistiques" du profil (US-21).
class StatsTab extends StatefulWidget {
  const StatsTab({super.key});

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  final ProfileService _service = ProfileService();
  ProfileStats? _stats;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _service.getStats();
      if (mounted) setState(() => _stats = data);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return AlertBanner.error(_error!);
    if (_stats == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('Chargement...', style: TextStyle(color: AppColors.grey)),
      );
    }

    final cards = [
      ('Événements créés', _stats!.eventsCreated),
      ('Événements rejoints', _stats!.eventsJoined),
      ('À venir', _stats!.upcomingEvents),
      ('Passés', _stats!.pastEvents),
      ('Messages envoyés', _stats!.messagesSent),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cards.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.55,
      ),
      itemBuilder: (_, index) {
        final (label, value) = cards[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140E2A1F),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.grey,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
