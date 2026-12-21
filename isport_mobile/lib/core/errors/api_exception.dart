/// Erreur structurée retournée par le backend Spring Boot (`message`, `status`, `errors`).
class ApiException implements Exception {
  final String message;
  final int? status;
  final Map<String, String> errors;

  const ApiException(
    this.message, {
    this.status,
    this.errors = const {},
  });

  @override
  String toString() => message;
}
