/// Correspond à `com.isport.dto.EventDto` renvoyé par `/api/events`.
class SportEvent {
  final int id;
  final String titre;
  final String sport;
  final String? description;
  final String dateHeure;
  final String lieu;
  final double? latitude;
  final double? longitude;
  final int maxParticipants;
  final String statut; // OUVERT | COMPLET | ANNULE
  final int createurId;
  final String createurLogin;
  final int participantsCount;
  final bool joined;

  const SportEvent({
    required this.id,
    required this.titre,
    required this.sport,
    this.description,
    required this.dateHeure,
    required this.lieu,
    this.latitude,
    this.longitude,
    required this.maxParticipants,
    required this.statut,
    required this.createurId,
    required this.createurLogin,
    required this.participantsCount,
    required this.joined,
  });

  bool get isCancelled => statut == 'ANNULE';

  bool get isFull => participantsCount >= maxParticipants || statut == 'COMPLET';

  bool get isPast {
    final dt = DateTime.tryParse(dateHeure);
    if (dt == null) return false;
    return dt.isBefore(DateTime.now());
  }

  bool get isActive => !isCancelled && !isPast;

  factory SportEvent.fromJson(Map<String, dynamic> json) {
    return SportEvent(
      id: (json['id'] as num).toInt(),
      titre: json['titre'] as String? ?? '',
      sport: json['sport'] as String? ?? '',
      description: json['description'] as String?,
      dateHeure: json['dateHeure'] as String? ?? '',
      lieu: json['lieu'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      maxParticipants: (json['maxParticipants'] as num?)?.toInt() ?? 0,
      statut: json['statut'] as String? ?? 'OUVERT',
      createurId: (json['createurId'] as num?)?.toInt() ?? 0,
      createurLogin: json['createurLogin'] as String? ?? '',
      participantsCount: (json['participantsCount'] as num?)?.toInt() ?? 0,
      joined: json['joined'] as bool? ?? false,
    );
  }
}
