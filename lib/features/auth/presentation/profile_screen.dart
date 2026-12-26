import 'package:flutter/material.dart';
import '../data/auth_models.dart';
import '../data/mock_auth_repository.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import '../data/api_auth_repository.dart';

class ProfileScreen extends StatefulWidget {
  final AuthUser? user;

  const ProfileScreen({super.key, this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
 final _authProvider = AuthProvider(ApiAuthRepository(baseUrl: 'http://127.0.0.1:8000'));
  bool _isLoggingOut = false;

  @override
  void dispose() {
    _authProvider.dispose();
    super.dispose();
  }

  Future<void> _onLogoutPressed() async {
    setState(() => _isLoggingOut = true);
    await _authProvider.logout();
    if (!mounted) return;
    setState(() => _isLoggingOut = false);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user ?? _authProvider.user;
    final displayName = (user?.name != null && user!.name!.trim().isNotEmpty)
        ? user.name!
        : 'بشير';
    final displayPhone = (user?.phone != null && user!.phone.trim().isNotEmpty)
        ? user.phone
        : 'غير محدد بعد';

    return Scaffold(
      appBar: AppBar(title: const Text('الملف الشخصي')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.badge),
                title: const Text('الاسم'),
                subtitle: Text(displayName),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('رقم الموبايل'),
                subtitle: Text(displayPhone),
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: _isLoggingOut ? null : _onLogoutPressed,
              icon: _isLoggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout),
              label: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }
}