import 'package:flutter/material.dart';

/// Original Tathya Palette
/// Dark Green: #0A3323
/// Moss Green: #839958
/// Beige: #F7F4D5
/// Rosy Brown: #D3968C
/// Midnight Green: #105666
class AppColors {
  AppColors._();

  // Core Original Tathya Palette
  static const Color darkGreen = Color(0xFF0A3323);
  static const Color mossGreen = Color(0xFF839958);
  static const Color beige = Color(0xFFF7F4D5);
  static const Color rosyBrown = Color(0xFFD3968C);
  static const Color midnightGreen = Color(0xFF105666);

  // Backgrounds & Surface Variations
  static const Color backgroundBeige = Color(0xFFF9F7E8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceBeigeLight = Color(0xFFF2EFC9);
  static const Color surfaceDark = Color(0xFF072619);
  static const Color sidebarBackground = Color(0xFF0A3323);
  static const Color cardBorderLight = Color(0xFFE2E6CD);
  static const Color cardBorderDark = Color(0xFF184935);

  // Engine Accents
  static const Color claimGapAccent = Color(0xFFD3968C);
  static const Color ghostMarketAccent = Color(0xFF105666);
  static const Color demandGhostAccent = Color(0xFF839958);

  // Text Colors
  static const Color textDarkPrimary = Color(0xFF072619);
  static const Color textDarkSecondary = Color(0xFF105666);
  static const Color textDarkMuted = Color(0xFF536952);

  static const Color textLightPrimary = Color(0xFFF7F4D5);
  static const Color textLightSecondary = Color(0xFF839958);
  static const Color textLightMuted = Color(0xFFA5B884);

  // Status & Feedback Colors
  static const Color statusSuccess = Color(0xFF839958);
  static const Color statusWarning = Color(0xFFD3968C);
  static const Color statusInfo = Color(0xFF105666);
  static const Color statusActive = Color(0xFF0A3323);

  // Shadows & Gradients
  static const Color shadowColor = Color(0x140A3323);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0A3323), Color(0xFF0E402D), Color(0xFF105666)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFBF9EE)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF839958), Color(0xFF6B8043)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
