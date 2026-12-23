import 'package:flutter/material.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String catalog = '/catalog';
  static const String cartCheckout = '/cart-checkout';
  static const String myOrders = '/my-orders';
  static const String librarianOrders = '/librarian-orders';
  static const String addBook = '/add-book';
  static const String reports = '/reports';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return _placeholderRoute(settings, 'Login');
      case AppRoutes.register:
        return _placeholderRoute(settings, 'Register');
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
