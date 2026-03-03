import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF6366F1); // Indigo moderne
  static const background = Color(0xFFF8FAFC); // Gris très clair
  static const cardBackground = Colors.white;
  static const textDark = Color(0xFF1E293B);
  static const textGrey = Color(0xFF64748B);
  static const income = Color(0xFF10B981); // Vert émeraude
  static const expense = Color(0xFFEF4444); // Rouge corail
}

final appTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: AppColors.background,
  textTheme: GoogleFonts.plusJakartaSansTextTheme(),
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
);