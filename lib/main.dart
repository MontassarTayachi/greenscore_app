import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:greenscore_app/screens/product_list_screen.dart';
import 'package:greenscore_app/screens/login_screen.dart';
import 'package:greenscore_app/screens/register_screen.dart';
import 'package:greenscore_app/screens/profile_screen.dart';
import 'package:greenscore_app/screens/splash_screen.dart';
import 'package:greenscore_app/screens/my_orders_screen.dart';

Future<void> main() async {
  await dotenv.load();
  runApp(const GreenScoreApp());
}

class GreenScoreApp extends StatelessWidget {
  const GreenScoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenScore',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E9A57)),
        scaffoldBackgroundColor: const Color(0xFFF4FAF6),
        appBarTheme: const AppBarTheme(centerTitle: false),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
      routes: <String, WidgetBuilder>{
        '/splash': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/home': (_) => const ProductListScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/orders': (_) => const MyOrdersScreen(),
      },
    );
  }
}
