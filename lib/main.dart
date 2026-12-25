import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final authProvider = AuthProvider();
  final cartProvider = CartProvider();

  await Future.wait([
    authProvider.init(),
    cartProvider.load(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: cartProvider),
      ],
      child: const PerpusDupatApp(),
    ),
  );
}

class PerpusDupatApp extends StatelessWidget {
  const PerpusDupatApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      title: 'Perpus Dupat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: !auth.isInitialized
          ? const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            )
          : auth.isAuthenticated
              ? const MainShell()
              : const LoginScreen(),
    );
  }
}
