/// Correspond à `com.isport.dto.ProfileDto`.
class ProfileModel {
  final int id;
  final String login;
  final String email;
  final String role;
  final String createdAt;
  final String? photoUrl;

  const ProfileModel({
    required this.id,
    required this.login,
    required this.email,
    required this.role,
    required this.createdAt,
    this.photoUrl,
  });

  String get initials {
    if (login.isEmpty) return '?';
    return login.length >= 2
        ? login.substring(0, 2).toUpperCase()
        : login.toUpperCase();
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: (json['id'] as num).toInt(),
      login: json['login'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'JOUEUR',
      createdAt: json['createdAt'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
    );
  }
}
