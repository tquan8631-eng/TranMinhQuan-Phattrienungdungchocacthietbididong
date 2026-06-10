class AuthUser {
  final String token;
  final String? name;
  final String? email;
  final String? message;

  const AuthUser({
    required this.token,
    this.name,
    this.email,
    this.message,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      token: (json['token'] ?? '').toString(),
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      message: json['message']?.toString(),
    );
  }

  Map<String, String> toStorage() => {
        'token': token,
        'name': name ?? '',
        'email': email ?? '',
      };
}
