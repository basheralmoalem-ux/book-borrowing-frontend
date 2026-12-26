import 'package:flutter/material.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/profile_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/verify_otp_screen.dart';

// تثبيت أسماء الروابط
class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String catalog = '/catalog';
  static const String cartCheckout = '/cart-checkout';
  static const String myOrders = '/my-orders';
  static const String librarianOrders = '/librarian-orders';
  static const String addBook = '/add-book';
  static const String reports = '/reports';
  static const String verifyOtp = '/verify-otp';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case AppRoutes.profile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
case AppRoutes.verifyOtp:
  final phone = settings.arguments as String? ?? '';
  return MaterialPageRoute(
    settings: settings,
    builder: (_) => VerifyOtpScreen(phone: phone),
  );

      case AppRoutes.catalog:
        return _placeholderRoute(settings, 'Catalog');
      case AppRoutes.cartCheckout:
        return _placeholderRoute(settings, 'Cart & Checkout');
      case AppRoutes.myOrders:
        return _placeholderRoute(settings, 'My Orders');
      case AppRoutes.librarianOrders:
        return _placeholderRoute(settings, 'Librarian Orders');
      case AppRoutes.addBook:
        return _placeholderRoute(settings, 'Add Book');
      case AppRoutes.reports:
        return _placeholderRoute(settings, 'Reports');
      default:
        return _placeholderRoute(settings, 'Not Found');
    }
  }

  static MaterialPageRoute<dynamic> _placeholderRoute(
    RouteSettings settings,
    String title,
  ) {
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: Text('$title screen')),
      ),
    );
  }
}