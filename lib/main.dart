import 'package:flutter/material.dart';

import 'package:basheer_flutter_my_first_app/core/theme/app_theme.dart';
import 'features/catalog/screens/home_screen.dart';
import 'package:basheer_flutter_my_first_app/features/orders/presentation/screens/cart_checkout_screen.dart';
import 'package:basheer_flutter_my_first_app/features/orders/presentation/screens/my_orders_screen.dart';

void main() {
  runApp(const LibraryNavigationApp());
}

class LibraryNavigationApp extends StatelessWidget {
  const LibraryNavigationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Basheer Library',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
      routes: <String, WidgetBuilder>{
        '/home': (_) => const HomeScreen(),
        '/cart': (_) => const CartCheckoutScreen(),
        '/my-orders': (_) => const MyOrdersScreen(),
      },
    );
  }
}