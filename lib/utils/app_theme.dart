import 'package:flutter/material.dart';

// One theme for the whole app, so all screens look the same.
// Change the colors here and the whole app changes.
const _background = Color(0xFFF6F7F9);

final appTheme = ThemeData(
  useMaterial3: true,
  colorSchemeSeed: Colors.teal,
  scaffoldBackgroundColor: _background,
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    scrolledUnderElevation: 0,
    backgroundColor: _background,
    foregroundColor: Colors.black87,
    titleTextStyle: TextStyle(
      color: Colors.black87,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),
  // All cards: white, rounded, soft border instead of a heavy shadow
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Colors.grey.shade200),
    ),
  ),
  // All text fields (login, sign up, search): white, rounded, no border line
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  ),
  // All main buttons: teal, rounded
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.teal,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
);
