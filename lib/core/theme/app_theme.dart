import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get light {
    const primary = Color(0xFF2563EB);

    return ThemeData(
      primaryColor: primary,
      scaffoldBackgroundColor:  Color(0xFFF7F8FB),
      appBarTheme:  AppBarTheme(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
    );
  }
}