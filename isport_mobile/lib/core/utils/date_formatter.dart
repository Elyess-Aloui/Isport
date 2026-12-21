/// Formatage de dates en français (équivalent à `toLocaleString("fr-FR", ...)`).
class DateFormatter {
  DateFormatter._();

  static const List<String> _monthsLong = [
    'janvier',
    'février',
    'mars',
    'avril',
    'mai',
    'juin',
    'juillet',
    'août',
    'septembre',
    'octobre',
    'novembre',
    'décembre',
  ];

  static const List<String> _monthsShort = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];

  static const List<String> _weekdaysLong = [
    'lundi',
    'mardi',
    'mercredi',
    'jeudi',
    'vendredi',
    'samedi',
    'dimanche',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');

  static DateTime? parse(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse(iso);
  }

  /// Ex : `21 déc. 2026, 18:30`
  static String mediumDateTime(String? iso) {
    final dt = parse(iso);
    if (dt == null) return 'Date non disponible';
    return '${dt.day} ${_monthsShort[dt.month - 1]} ${dt.year}, ${_two(dt.hour)}:${_two(dt.minute)}';
  }

  /// Ex : `lundi 21 décembre 2026 à 18:30`
  static String fullDateTime(String? iso) {
    final dt = parse(iso);
    if (dt == null) return 'Non disponible';
    final dayName = _weekdaysLong[dt.weekday - 1];
    return '$dayName ${dt.day} ${_monthsLong[dt.month - 1]} ${dt.year} à ${_two(dt.hour)}:${_two(dt.minute)}';
  }

  /// Ex : `21 décembre 2026`
  static String longDate(String? iso) {
    final dt = parse(iso);
    if (dt == null) return 'Non disponible';
    return '${dt.day} ${_monthsLong[dt.month - 1]} ${dt.year}';
  }

  /// Ex : `21/12 18:30` (pour les messages du chat)
  static String shortChatTime(String? iso) {
    final dt = parse(iso);
    if (dt == null) return '';
    return '${_two(dt.day)}/${_two(dt.month)} ${_two(dt.hour)}:${_two(dt.minute)}';
  }

  /// Ex : `2026-12-21` (pour le filtrage par date)
  static String isoDate(DateTime dt) {
    return '${dt.year}-${_two(dt.month)}-${_two(dt.day)}';
  }

  /// Ex : `18:30`
  static String isoTime(int hour, int minute) {
    return '${_two(hour)}:${_two(minute)}';
  }

  /// Format attendu par `LocalDateTime` côté Spring Boot : `YYYY-MM-DDTHH:mm:00`
  static String backendLocalDateTime(DateTime date, int hour, int minute) {
    return '${isoDate(date)}T${isoTime(hour, minute)}:00';
  }
}
