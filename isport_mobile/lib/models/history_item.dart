/// Correspond à `com.isport.dto.HistoryItemDto`.
class HistoryItem {
  final int eventId;
  final String titre;
  final String sport;
  final String lieu;
  final String dateHeure;
  final String statut;
  final String role; // ORGANISATEUR | PARTICIPANT

  const HistoryItem({
    required this.eventId,
    required this.titre,
    required this.sport,
    required this.lieu,
    required this.dateHeure,
    required this.statut,
    required this.role,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      eventId: (json['eventId'] as num?)?.toInt() ?? 0,
      titre: json['titre'] as String? ?? '',
      sport: json['sport'] as String? ?? '',
      lieu: json['lieu'] as String? ?? '',
      dateHeure: json['dateHeure'] as String? ?? '',
      statut: json['statut'] as String? ?? 'OUVERT',
      role: json['role'] as String? ?? 'PARTICIPANT',
    );
  }
}
