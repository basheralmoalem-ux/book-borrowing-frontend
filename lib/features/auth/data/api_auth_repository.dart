import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_models.dart';
import 'auth_repository.dart';

class ApiAuthRepository implements AuthRepository {
  final String baseUrl; // مثال: http://127.0.0.1:8000 
  String? _token;

  ApiAuthRepository({required this.baseUrl, String? initialToken})
      : _token = initialToken;

  Map<String, String> _headers({bool withAuth = false}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withAuth && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  @override
  Future<AuthSession> registerByPhone({
    required String phone,
    required String password,
    String? name,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/register'),
      headers: _headers(),
      body: jsonEncode({
        'phone': phone,
        'password': password,
        if (name != null && name.isNotEmpty) 'name': name,
      }),
    );

    final data = _decodeObject(res);
    final session = _parseSession(data, fallbackPhone: phone, fallbackName: name);
    _token = session.token;
    return session;
  }

  @override
  Future<AuthSession> login({
    required String phone,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/login'),
      headers: _headers(),
      body: jsonEncode({
        'phone': phone,
        'password': password,
      }),
    );

    final data = _decodeObject(res);
    final session = _parseSession(data, fallbackPhone: phone);
    _token = session.token;
    return session;
  }

  @override
  Future<void> logout() async {
    if (_token != null && _token!.isNotEmpty) {
      final res = await http.post(
        Uri.parse('$baseUrl/api/logout'),
        headers: _headers(withAuth: true),
      );
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('فشل تسجيل الخروج (${res.statusCode})');
      }
    }
    _token = null;
  }

  @override
  Future<AuthUser> getProfile() async {
    // بالـ README الحالي ما في GET /api/profile، فإذا احتجتو من الباك عدّل المسار هون
    final res = await http.get(
      Uri.parse('$baseUrl/api/user'),
      headers: _headers(withAuth: true),
    );
    final data = _decodeObject(res);
    final userMap = (data['user'] is Map<String, dynamic>)
        ? data['user'] as Map<String, dynamic>
        : data;

    return AuthUser(
      id: (userMap['id'] ?? '').toString(),
      phone: (userMap['phone'] ?? '').toString(),
      name: userMap['name']?.toString(),
    );
  }

  Map<String, dynamic> _decodeObject(http.Response res) {
    final decoded = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body);
    final map = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return map;
    }

    final message = map['message']?.toString() ?? 'فشل الطلب (${res.statusCode})';
    throw Exception(message);
  }

  AuthSession _parseSession(
    Map<String, dynamic> data, {
    required String fallbackPhone,
    String? fallbackName,
  }) {
    final nestedData =
        data['data'] is Map<String, dynamic> ? data['data'] as Map<String, dynamic> : data;

    final token = (nestedData['token'] ??
            nestedData['access_token'] ??
            data['token'] ??
            data['access_token'] ??
            '')
        .toString();

    final userMap = nestedData['user'] is Map<String, dynamic>
        ? nestedData['user'] as Map<String, dynamic>
        : (data['user'] is Map<String, dynamic> ? data['user'] as Map<String, dynamic> : nestedData);

    final user = AuthUser(
      id: (userMap['id'] ?? '').toString(),
      phone: (userMap['phone'] ?? fallbackPhone).toString(),
      name: (userMap['name'] ?? fallbackName)?.toString(),
    );

    return AuthSession(token: token, user: user);
  }
}