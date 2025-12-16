// utils/constants.dart

import 'package:flutter/material.dart';

// =======================================================================
// --- APP INFO ---
// =======================================================================
const String kAppName = 'Appliance Shop';

// =======================================================================
// --- COLORS (Premium Theme) ---
// =======================================================================

// Primary brand colors
const Color kPrimaryColor = Color(0xFF003366); // Deep Navy Blue
const Color kAccentColor = Color(0xFFFFAA00);  // Bright Orange / Gold

// Backgrounds & surfaces
const Color kBackgroundColor = Color(0xFFF0F4F8); // Light Gray-Blue
const Color kCardColor = Colors.white;

// Text colors
const Color kTextColor = Color(0xFF333333);       // Main text color
const Color kSubTextColor = Color(0xFF777777);    // Secondary text

// System & utility colors
const Color kDangerColor = Color(0xFFD32F2F);     // Errors / Delete / Logout
const Color kSuccessColor = Color(0xFF388E3C);    // Success messages
const Color kWarningColor = Color(0xFFF57C00);    // Warnings
const Color kInfoColor = Color(0xFF1976D2);       // Informational messages

// utils/constants.dart (Add these lines)

// --- DARK MODE COLORS ---
const Color kDarkBackgroundColor = Color(0xFF121212); // Almost black
const Color kDarkCardColor = Color(0xFF1E1E1E); // Slightly lighter for cards
// kPrimaryColor and kAccentColor can remain the same and will be used as primary/accent in both themes.

// =======================================================================
// --- SPACING & UI CONSTANTS ---
// =======================================================================
const double kPadding = 16.0;
const double kSmallPadding = 8.0;
const double kLargePadding = 24.0;

const double kBorderRadius = 12.0;
const double kCardElevation = 4.0;


const String kAdminRole = 'admin';
const String kUserRole = 'user';
// =======================================================================
// --- PAYMENT & BUSINESS LOGIC ---
// =======================================================================

// Payment Methods
const String kPaymentMethodCOD = 'Cash on Delivery';
const String kPaymentMethodOnline = 'Online Payment';

// =======================================================================
// --- ANIMATION & UI TIMINGS ---
// =======================================================================
const Duration kSnackBarDuration = Duration(seconds: 2);
const Duration kPageTransitionDuration = Duration(milliseconds: 300);
