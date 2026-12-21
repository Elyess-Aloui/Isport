/// Correspond à `com.isport.dto.UserDto`.
class UserModel {
  final int id;
  final String login;
  final String email;
  final String role;

  const UserModel({
    required this.id,
    required this.login,
    required this.email,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num).toInt(),
      login: json['login'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'JOUEUR',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'login': login,
        'email': email,
        'role': role,
      };
}
