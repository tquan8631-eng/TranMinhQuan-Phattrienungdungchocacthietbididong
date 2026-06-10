import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFFE53935);
  static const Color black = Color(0xFF1A1A1A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey = Color(0xFFF5F5F5);
  static const Color greyText = Color(0xFF9E9E9E);
  static const Color greyBorder = Color(0xFFE0E0E0);
  static const Color starColor = Color(0xFFFFB300);

  static ThemeData lightTheme = ThemeData(
    primaryColor: primary,
    scaffoldBackgroundColor: white,
    colorScheme: const ColorScheme.light(
      primary: primary,
      secondary: black,
    ),
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: white,
      elevation: 0,
      iconTheme: IconThemeData(color: black),
      titleTextStyle: TextStyle(
        color: black,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      border: const UnderlineInputBorder(
        borderSide: BorderSide(color: greyBorder),
      ),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: greyBorder),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: black),
      ),
      labelStyle: const TextStyle(color: greyText, fontSize: 12),
      hintStyle: const TextStyle(color: greyText),
    ),
  );
}
