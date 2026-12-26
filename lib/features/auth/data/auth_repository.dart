import 'auth_models.dart';

abstract class AuthRepository {
  Future<AuthSession> registerByPhone({
    required String phone,
    required String password,
    String? name,
  });

  Future<AuthSession> login({
    required String phone,
    required String password,
  });

  Future<void> logout();

  Future<AuthUser> getProfile();
}