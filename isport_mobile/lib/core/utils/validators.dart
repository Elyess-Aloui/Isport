import '../constants/sport_constants.dart';

/// Validations côté client identiques à `frontend/src/pages/` et `EventForm.jsx`.
class Validators {
  Validators._();

  static final RegExp emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static bool isValidEmail(String email) => emailRegex.hasMatch(email.trim());

  static Map<String, String> validateRegister({
    required String login,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final e = <String, String>{};
    if (login.trim().length < 3) {
      e['login'] = 'Le login doit contenir au moins 3 caractères';
    }
    if (!isValidEmail(email)) {
      e['email'] = "L'email n'est pas valide";
    }
    if (password.length < 8) {
      e['password'] = 'Le mot de passe doit contenir au moins 8 caractères';
    }
    if (confirmPassword != password) {
      e['confirmPassword'] = 'Les mots de passe ne correspondent pas';
    }
    return e;
  }

  static Map<String, String> validateEvent({
    required String titre,
    required String sport,
    required String lieu,
    required DateTime? date,
    required int? hour,
    required int? minute,
    required String maxParticipantsText,
  }) {
    final e = <String, String>{};
    if (titre.trim().isEmpty) e['titre'] = 'Le titre est obligatoire';
    if (sport.trim().isEmpty) e['sport'] = 'Le sport est obligatoire';
    if (lieu.trim().isEmpty) e['lieu'] = 'Le lieu est obligatoire';

    if (date == null || hour == null || minute == null) {
      e['dateHeure'] = "La date et l'heure sont obligatoires";
    } else {
      final chosen = DateTime(date.year, date.month, date.day, hour, minute);
      if (!chosen.isAfter(DateTime.now())) {
        e['dateHeure'] = 'La date doit être dans le futur';
      }
    }

    final max = int.tryParse(maxParticipantsText.trim());
    final limits = SportConstants.getLimits(sport);
    if (max == null || max < limits.min || max > limits.max) {
      final label = sport.trim().isEmpty ? 'ce sport' : sport.trim();
      e['maxParticipants'] =
          'Pour $label, le nombre de joueurs doit être entre ${limits.min} et ${limits.max}';
    }
    return e;
  }
}
