import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/constants/sport_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/history_item.dart';
import '../../services/profile_service.dart';
import '../common/alert_banner.dart';
import '../common/status_badge.dart';

/// Onglet "Historique" du profil (US-20 : événements à venir et passés).
class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  final ProfileService _service = ProfileService();
  List<HistoryItem>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _service.getHistory();
      if (mounted) setState(() => _items = data);
    } catch (err) {
      if (mounted) setState(() => _error = err.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return AlertBanner.error(_error!);
    if (_items == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('Chargement...', style: TextStyle(color: AppColors.grey)),
      );
    }

    final now = DateTime.now();
    final upcoming = _items!
        .where((i) {
          final dt = DateFormatter.parse(i.dateHeure);
          return dt != null && !dt.isBefore(now);
        })
        .toList()
      ..sort((a, b) => a.dateHeure.compareTo(b.dateHeure));

    final past = _items!
        .where((i) {
          final dt = DateFormatter.parse(i.dateHeure);
          return dt == null || dt.isBefore(now);
        })
        .toList()
      ..sort((a, b) => b.dateHeure.compareTo(a.dateHeure));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HistorySection(
          title: 'À venir',
          items: upcoming,
          emptyMessage: 'Aucun événement à venir.',
        ),
        const SizedBox(height: 20),
        _HistorySection(
          title: 'Passés',
          items: past,
          emptyMessage: 'Aucun événement passé.',
        ),
      ],
    );
  }
}

class _HistorySection extends StatelessWidget {
  final String title;
  final List<HistoryItem> items;
  final String emptyMessage;

  const _HistorySection({
    required this.title,
    required this.items,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$title (${items.length})',
          style: const TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Text(emptyMessage, style: const TextStyle(color: AppColors.grey))
        else
          ...items.map(
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.eventDetails,
                  arguments: i.eventId,
                ),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x140E2A1F),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              i.titre,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.dark,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${i.sport} · ${i.lieu} · ${DateFormatter.mediumDateTime(i.dateHeure)}',
                              style: const TextStyle(
                                color: AppColors.grey,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          StatusBadge(
                            label: SportConstants.labelRoleEvent(i.role),
                          ),
                          if (i.statut != 'OUVERT') ...[
                            const SizedBox(height: 4),
                            StatusBadge.fromStatut(i.statut),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
