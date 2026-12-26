import 'package:flutter/foundation.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;

  AuthProvider(this._repository);

  AuthUser? _user;
  String? _token;
  bool _isLoading = false;

  AuthUser? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;

  Future<void> login(String phone, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final session = await _repository.login(phone: phone, password: password);
      _user = session.user;
      _token = session.token;
    } catch (e) {
      debugPrint('Login error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String phone, String password, {String? name}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final session = await _repository.registerByPhone(
        phone: phone,
        password: password,
        name: name,
      );
      _user = session.user;
      _token = session.token;
    } catch (e) {
      debugPrint('Register error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.logout();
      _user = null;
      _token = null;
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
