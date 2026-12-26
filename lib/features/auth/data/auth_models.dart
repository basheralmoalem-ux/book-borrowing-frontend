class AuthUser {
  final String id;
  final String phone;
  final String? name;

  const AuthUser({required this.id, required this.phone, this.name});
}

class AuthSession {
  final String token;
  final AuthUser user;

  const AuthSession({required this.token, required this.user});
}