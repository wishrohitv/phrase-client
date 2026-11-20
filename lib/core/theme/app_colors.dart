import 'package:flutter/material.dart';

import '../models/user.dart';

abstract class AppColors {
  // ── Theme variables (matching Carbon Design System) ──────────────────────
  static const Color uiBackground = Color(0xFF161616);
  static const Color ui01 = Color(0xFF1F1F1F);
  static const Color ui02 = Color(0xFF262626);
  static const Color ui03 = Color(0xFF303030);
  static const Color ui04 = Color(0xFF4D4D4D);
  static const Color ui05 = Color(0xFF666666);

  static const Color textPrimary = Color(0xFFFAFAFA);
  static const Color textSecondary = Color(0xFFBEBEBE);
  static const Color onSurface = Color(0xFFFAFAFA);
  static const Color onSurfaceVariant = Color(0xFFBEBEBE);
  static const Color outlineVariant = Color(0xFF4D4D4D);

  static const Color primary = Color(0xFF0F62FE);
  static const Color primaryHover = Color(0xFF0353E9);
  static const Color primaryActive = Color(0xFF0043C8);
  static const Color interactive04 = Color(0xFF262626);
  static const Color textOnColor = Color(0xFFFAFAFA);
  static const Color textHelper = Color(0xFFBEBEBE);
  static const Color secondary = Color(0xFF262626);
  static const Color overlay = Color(0x80161616);

  static const Color supportSuccess = Color(0xFF24A148);
  static const Color supportWarning = Color(0xFFFA772E);
  static const Color supportError = Color(0xFFCF3E3E);

  static const Color navBarBg = Color(0xFF1F1F1F);
  static const Color navBarBorder = Color(0xFF4D4D4D);
  static const Color divider = Color(0xFF4D4D4D);

  // ── Tag colors for vocabulary types ──────────────────────────────────────
  static const Color tagCool = Color(0xFF0F62FE);
  static const Color tagWarm = Color(0xFFC9190B);
  static const Color tagPurple = Color(0xFF703FC0);
  static const Color tagGreen = Color(0xFF24A148);

  // ── Surface container (for cards) ────────────────────────────────────────
  static const Color surfaceContainer = Color(0xFF262626);

  // ── Helper methods ───────────────────────────────────────────────────────
  static bool isAdmin(User? user) => user?.role.toLowerCase() == 'admin';
}
