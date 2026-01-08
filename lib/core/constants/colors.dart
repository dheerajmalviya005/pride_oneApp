import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  /* =========================================================
   * BRAND
   * =======================================================*/
  static const Color primary = Color(0xFFFDAF17); // Brand yellow
  static const Color primaryAlt = Color(0xFFFFA900);
  static const Color primaryAmber = Color(0xFFF59E0B);

  /* =========================================================
   * LIGHT MODE COLORS
   * =======================================================*/
  static const Color lightBg = Color(0xFFFFFBEB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);

  static const Color lightText = Color(0xFF1D1D1D);
  static const Color lightTextMuted = Color(0xFF5E5E5E);
  static const Color lightTextMuted2 = Color(0xFF929292);
  static const Color lightTextWarm = Color(0xFF57534E);

  static const Color lightBorder = Color(0xFFD4D4D4);
  static const Color lightDivider = Color(0xFFBABABA);
  static const Color lightMuted2 = Color(0xFF929292);

  static const Color lightSuccess = Color(0xFF21BF73);
  static const Color lightSuccessSoft = Color(0xFFF3FFF9);
  static const Color lightSuccessMuted = Color(0xFF5EAE8A);

  static const Color white = Color(0xFFFFFFFF);

  static const Color lightDanger = Color(0xFFFF0008);
  static const Color lightDangerSoft = Color(0xFFFFF1F1);

  static const Color lightSurfaceSoft = Color(0xFFFFF0CD);
  static const Color lightSurfaceWarm = Color(0xFFFFEECC);
  static const Color lightSurfaceWarm2 = Color(0xFFFFEFAF);

  // ✅ LIGHT: #FFEDED -> WHITE
  static const LinearGradient lightPageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFEDED), Color(0xFFFFFFFF)],
    stops: [0.0, 0.1],
  );

  /* =========================================================
   * DARK MODE COLORS
   * =======================================================*/
  static const Color darkBg = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF121212);
  static const Color darkCard = Color(0xFF151515);

  static const Color darkText = Color(0xFFEDEDED);
  static const Color darkTextMuted = Color(0xFF7C7C7C);
  static const Color darkTextMuted2 = Color(0xFFA3A3A3);

  static const Color darkBorder = Color(0xFF2A2A2A);

  static const Color darkSuccess = Color(0xFF21BF73);
  static const Color darkSuccessAlt = Color(0xFF58BD7D);
  static const Color darkMuted2 = Color(0xFFA3A3A3);

  static const Color darkDanger = Color(0xFFFF0008);

  // ✅ DARK: #FFEDED -> BLACK (as you want)
  static const LinearGradient darkPageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color.fromARGB(255, 0, 0, 0), Color.fromARGB(255, 0, 0, 0)],
    stops: [0.0, 0.1],
  );

  static const Color overlay = Color(0xBF3E3232);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) => isDark(context) ? darkBg : lightBg;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color card(BuildContext context) =>
      isDark(context) ? darkCard : lightCard;

  static Color text(BuildContext context) =>
      isDark(context) ? darkText : lightText;

  static Color textMuted(BuildContext context) =>
      isDark(context) ? darkTextMuted : lightTextMuted;

  static Color border(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static Color success(BuildContext context) =>
      isDark(context) ? darkSuccess : lightSuccess;

  static Color danger(BuildContext context) =>
      isDark(context) ? darkDanger : lightDanger;

  // ✅ Auto choose based on theme
  static LinearGradient pageGradient(BuildContext context) =>
      isDark(context) ? darkPageGradient : lightPageGradient;
}
