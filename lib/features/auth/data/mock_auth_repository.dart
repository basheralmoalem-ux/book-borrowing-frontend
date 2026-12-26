import 'auth_models.dart';
import 'auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  AuthUser? _currentUser;

  @override
  Future<AuthSession> registerByPhone({
    required String phone,
    required String password,
    String? name,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = AuthUser(
      id: '1',
      phone: phone,
      name: (name != null && name.trim().isNotEmpty) ? name.trim() : 'مستخدم جديد',
    );
    _currentUser = user;
    return AuthSession(token: 'mock_token', user: user);
  }

  @override
  Future<AuthSession> login({
    required String phone,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    final user = AuthUser(
      id: '1',
      phone: phone,
      name: _currentUser?.name ?? 'بشير',
    );
    _currentUser = user;
    return AuthSession(token: 'mock_token', user: user);
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
  }

  @override
  Future<AuthUser> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _currentUser ?? const AuthUser(id: '1', phone: '', name: 'زائر');
  }
}