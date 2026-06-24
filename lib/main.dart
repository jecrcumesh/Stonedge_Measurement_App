import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const StonedgeApp());
}

class StonedgeApp extends StatelessWidget {
  const StonedgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stonedge Measurement',

      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A3C5E),
        ),

        scaffoldBackgroundColor:
            const Color(0xFFF5F6F8),

        appBarTheme: const AppBarTheme(
          backgroundColor:
              Color(0xFF1A3C5E),
          foregroundColor:
              Colors.white,
          centerTitle: true,
          elevation: 0,
        ),

        floatingActionButtonTheme:
            const FloatingActionButtonThemeData(
          backgroundColor:
              Color(0xFFD4AF37),
          foregroundColor:
              Colors.black,
        ),

        cardTheme: CardThemeData(
          elevation: 3,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(16),
          ),
        ),

        inputDecorationTheme:
            InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),
      ),

      home: const HomeScreen(),
    );
  }
}