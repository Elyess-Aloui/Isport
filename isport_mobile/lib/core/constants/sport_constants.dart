/// Constantes métier partagées avec `frontend/src/`.
class SportLimits {
  final int min;
  final int max;

  const SportLimits({required this.min, required this.max});
}

class SportConstants {
  SportConstants._();

  static const Map<String, String> statuts = {
    'OUVERT': 'Ouvert',
    'COMPLET': 'Complet',
    'ANNULE': 'Annulé',
  };

  static const Map<String, String> roles = {
    'JOUEUR': 'Joueur',
  };

  static const Map<String, String> rolesEvent = {
    'ORGANISATEUR': 'Organisateur',
    'PARTICIPANT': 'Participant',
  };

  static const Map<String, String> notificationTypes = {
    'NOUVEAU_MESSAGE': 'Nouveau message',
    'EVENEMENT_MODIFIE': 'Événement modifié',
    'EVENEMENT_ANNULE': 'Événement annulé',
  };

  static const Map<String, SportLimits> sportLimits = {
    'football': SportLimits(min: 2, max: 11),
    'basket': SportLimits(min: 2, max: 10),
    'basketball': SportLimits(min: 2, max: 10),
    'tennis': SportLimits(min: 2, max: 4),
    'volley': SportLimits(min: 2, max: 12),
    'volleyball': SportLimits(min: 2, max: 12),
    'handball': SportLimits(min: 2, max: 14),
    'padel': SportLimits(min: 2, max: 4),
  };

  static SportLimits getLimits(String sport) {
    final key = sport.trim().toLowerCase();
    return sportLimits[key] ?? const SportLimits(min: 2, max: 100);
  }

  static const String defaultSportImage =
      'https://images.unsplash.com/photo-1461896836934-ffe607ba8211?w=900&auto=format&fit=crop';

  static String getSportImage(String? sport) {
    final name = (sport ?? '').toLowerCase();
    if (name.contains('football')) {
      return 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=900&auto=format&fit=crop';
    }
    if (name.contains('basket') || name.contains('basquet')) {
      return 'https://images.unsplash.com/photo-1546519638-68e109498ffc?w=900&auto=format&fit=crop';
    }
    if (name.contains('tennis')) {
      return 'https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=900&auto=format&fit=crop';
    }
    if (name.contains('volley')) {
      return 'https://images.unsplash.com/photo-1592656094267-764a45160876?w=900&auto=format&fit=crop';
    }
    return defaultSportImage;
  }

  static String labelStatut(String statut) => statuts[statut] ?? statut;
  static String labelRole(String role) => roles[role] ?? role;
  static String labelRoleEvent(String role) => rolesEvent[role] ?? role;
  static String labelNotifType(String type) => notificationTypes[type] ?? type;
}
