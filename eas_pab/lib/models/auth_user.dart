class AuthUser {
  final String id;
  final String name;
  final String email;
  final String? profilePhotoPath;

  AuthUser({
    required this.id,
    required this.name,
    required this.email,
    this.profilePhotoPath,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      profilePhotoPath: json['profilePhotoPath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profilePhotoPath': profilePhotoPath,
    };
  }
}
