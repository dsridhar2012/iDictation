// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppTheme {
  static const ink = Color(0xFF18302D);
  static const green = Color(0xFF25C58A);
  static const muted = Color(0xFF71817D);
  static const canvas = Color(0xFFF2F7F5);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.light,
          surface: Colors.white,
        ),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(
            color: ink,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          bodyMedium: TextStyle(color: ink, height: 1.5),
        ),
      );
}
