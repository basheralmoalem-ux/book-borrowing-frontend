import 'package:flutter/material.dart';
import '../data/mock_auth_repository.dart';
import '../providers/auth_provider.dart';
import 'profile_screen.dart';
import 'verify_otp_screen.dart';
import '../data/api_auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authProvider = AuthProvider(ApiAuthRepository(baseUrl: 'http://127.0.0.1:8000'));

  @override
  void initState() {
    super.initState();
    _authProvider.addListener(_onAuthChanged);
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _authProvider.removeListener(_onAuthChanged);
    _phoneController.dispose();
    _passwordController.dispose();
    _authProvider.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    if (phone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال رقم الموبايل وكلمة المرور')),
      );
      return;
    }

    await _authProvider.login(phone, password);
    if (!mounted) return;

if (_authProvider.user != null) {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => VerifyOtpScreen(
        phone: phone,
        user: _authProvider.user,
      ),
    ),
  );
}
    
    else {
ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تسجيل الدخول، حاول مرة أخرى')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _authProvider.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              enabled: !isLoading,
              decoration: const InputDecoration(
                labelText: 'رقم الموبايل',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              enabled: !isLoading,
              decoration: const InputDecoration(
                labelText: 'كلمة المرور',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isLoading ? null : _onLoginPressed,
                child: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('دخول'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () => Navigator.pushNamed(context, '/register'),
              child: const Text('إنشاء حساب جديد برقم الموبايل'),
            ),
          ],
        ),
      ),
    );
  }
}