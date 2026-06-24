import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const GridBalanceApp());
}

class GridBalanceApp extends StatelessWidget {
  const GridBalanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // 🔥 INICIO CORRECTO
      home: const LoginScreen(),

      // 🎨 TEMA CLARO GLOBAL
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),

        colorScheme: const ColorScheme.light(
          primary: Color(0xFF2F80ED),
          secondary: Color(0xFF27AE60),
          surface: Colors.white,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1F2937),
          elevation: 0,
        ),
      ),
    );
  }
}
