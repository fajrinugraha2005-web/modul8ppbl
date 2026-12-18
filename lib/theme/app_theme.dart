import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData buat(Brightness b) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFD84315), brightness: b),
        appBarTheme: const AppBarTheme(centerTitle: true),
      );
  static Color warnaStatus(String s) => s == 'Siaga'
      ? Colors.red
      : s == 'Waspada' ? Colors.orange : Colors.green;
}