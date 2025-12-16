// utils/app_theme.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart'; // Import constants for colors

// Make sure you have the 'shared_preferences' package added to your pubspec.yaml

class AppTheme with ChangeNotifier {
  static const _themeKey = "isDarkMode";
  
  bool _isDarkMode = false;

  AppTheme() {
    _loadThemeFromPrefs();
  }

  bool get isDarkMode => _isDarkMode;
  ThemeData get themeData => _isDarkMode ? darkTheme : lightTheme;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveThemeToPrefs();
    notifyListeners();
  }

  void _loadThemeFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    // We only call notifyListeners() here if we need to ensure the UI
    // reflects the loaded state immediately. In main.dart, we rely on the 
    // initial build, but keeping it here for completeness is good practice.
    notifyListeners(); 
  }

  void _saveThemeToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool(_themeKey, _isDarkMode);
  }
}

// --- LIGHT THEME DEFINITION (Customizable to match your old theme look) ---
final lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: kPrimaryColor, // Primary: Dark Blue
  hintColor: kAccentColor, // Accent: Orange
  colorScheme: ColorScheme.light(
    primary: kPrimaryColor,
    secondary: kAccentColor,
    background: kBackgroundColor, // White/Off-white
    onPrimary: Colors.white,
    onBackground: Colors.black87,
    surface: kCardColor, // Light grey/white for cards
    onSurface: Colors.black87, // Text color on cards/surfaces
  ),
  scaffoldBackgroundColor: kBackgroundColor,
  appBarTheme: const AppBarTheme(
    backgroundColor: kPrimaryColor, // Your original AppBar background
    foregroundColor: kCardColor, // Your original AppBar text color
    elevation: 0,
    iconTheme: IconThemeData(color: kCardColor),
    titleTextStyle: TextStyle(
      color: kCardColor, 
      fontSize: 20, 
      fontWeight: FontWeight.bold
    ),
  ),
  cardTheme: CardThemeData(
    color: kCardColor,
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kBorderRadius),
    ),
  ),
  // Default text color for general content
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.black87),
    bodyMedium: TextStyle(color: Colors.black54),
    titleMedium: TextStyle(color: Colors.black87),
    titleLarge: TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(kBorderRadius),
      borderSide: BorderSide.none,
    ),
    filled: true,
    fillColor: kCardColor, // Input fields background
  ),
);

// --- DARK THEME DEFINITION ---
final darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: kAccentColor, // Primary: Orange
  hintColor: kPrimaryColor, // Accent: Dark Blue
  colorScheme: ColorScheme.dark(
    primary: kAccentColor, // Orange for buttons/accents
    secondary: kPrimaryColor, 
    background: kDarkBackgroundColor, // Dark grey/black
    onPrimary: Colors.black,
    onBackground: Colors.white, // Text color on background
    surface: kDarkCardColor, // Slightly lighter dark grey for cards
    onSurface: Colors.white70, // Text color on cards/surfaces
  ),
  scaffoldBackgroundColor: kDarkBackgroundColor,
  appBarTheme: const AppBarTheme(
    backgroundColor: kDarkCardColor, // Dark background for AppBar
    foregroundColor: Colors.white,
    elevation: 0,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(
      color: Colors.white, 
      fontSize: 20, 
      fontWeight: FontWeight.bold
    ),
  ),
  cardTheme: CardThemeData(
    color: kDarkCardColor,
    elevation: 4,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(kBorderRadius),
    ),
  ),
  // Default text color for general content
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white70),
    bodyMedium: TextStyle(color: Colors.white54),
    titleMedium: TextStyle(color: Colors.white),
    titleLarge: TextStyle(color: kAccentColor, fontWeight: FontWeight.bold),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(kBorderRadius),
      borderSide: BorderSide.none,
    ),
    filled: true,
    fillColor: kDarkBackgroundColor.withOpacity(0.8), // Input fields background
  ),
);