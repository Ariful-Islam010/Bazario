import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // Primary Brand - Deep Indigo
  static const Color primary = Color(0xFF3D5AF1);
  static const Color primaryLight = Color(0xFF6B7FFF);
  static const Color primaryDark = Color(0xFF2541C9);
  static const Color primaryContainer = Color(0xFFE8EBFF);

  // Secondary - Vibrant Amber
  static const Color secondary = Color(0xFFF59E0B);
  static const Color secondaryLight = Color(0xFFFBBF24);
  static const Color secondaryDark = Color(0xFFD97706);
  static const Color secondaryContainer = Color(0xFFFFF3C4);

  // Surface & Background (Light)
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF8F9FE);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color dividerLight = Color(0xFFE8ECF4);

  // Surface & Background (Dark)
  static const Color surfaceDark = Color(0xFF1A1D2E);
  static const Color backgroundDark = Color(0xFF0F1120);
  static const Color cardDark = Color(0xFF252840);
  static const Color dividerDark = Color(0xFF2E3148);

  // Text (Light)
  static const Color textPrimaryLight = Color(0xFF0D0F1A);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textHintLight = Color(0xFFADB5BD);

  // Text (Dark)
  static const Color textPrimaryDark = Color(0xFFF1F3FF);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color textHintDark = Color(0xFF6B7280);

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningContainer = Color(0xFFFFF3C4);
  static const Color error = Color(0xFFEF4444);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoContainer = Color(0xFFDBEAFE);

  // Seller accent
  static const Color sellerPrimary = Color(0xFF059669);
  static const Color sellerLight = Color(0xFFD1FAE5);

  // Star / Rating
  static const Color starFilled = Color(0xFFFBBF24);
  static const Color starEmpty = Color(0xFFE5E7EB);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF3D5AF1), Color(0xFF6B7FFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bannerGradient = LinearGradient(
    colors: [Color(0xFF1E1B4B), Color(0xFF3D5AF1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sellerGradient = LinearGradient(
    colors: [Color(0xFF065F46), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTypography {
  AppTypography._();

  static TextTheme get textTheme => GoogleFonts.hindSiliguriTextTheme();

  // Display
  static TextStyle display1(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: color,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static TextStyle display2(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.3,
  );

  // Headlines
  static TextStyle headline1(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.3,
  );

  static TextStyle headline2(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.4,
  );

  static TextStyle headline3(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.4,
  );

  // Body
  static TextStyle body1(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.5,
  );

  static TextStyle body2(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: color,
    height: 1.5,
  );

  // Label
  static TextStyle label1(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: color,
    letterSpacing: 0.2,
  );

  static TextStyle label2(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.5,
  );

  // Button
  static TextStyle button(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: 0.3,
  );

  // Price
  static TextStyle price(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: color,
  );

  static TextStyle priceSmall(Color color) => GoogleFonts.hindSiliguri(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: color,
  );
}
