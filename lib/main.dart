import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const FinkuApp());
}

class FinkuApp extends StatelessWidget {
  const FinkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finku — Defensor Financiero',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC8F55A),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1B2A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D1B2A),
          foregroundColor: Color(0xFFC8F55A),
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A2E45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
