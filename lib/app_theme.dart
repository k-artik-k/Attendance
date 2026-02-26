// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF991F2A);
  static const Color secondary = Color(0xFFFFC61E);
  static const Color attended = Color(0xFF3B82F6);
  static const Color missed = Color(0xFFEF4444);
  static const Color cardBg = Color(0xFFF8F8F8);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color surfaceLight = Color(0xFFF3F4F6);

  // Border Radius
  static const double radius = 28.0;
  static final BorderRadius borderRadius = BorderRadius.circular(radius);

  // Animation Duration
  static const Duration animDuration = Duration(milliseconds: 400);
  static const Curve animCurve = Curves.easeInOutCubic;

  // Text Styles
  static TextStyle heroPercentage() => GoogleFonts.montserrat(
        fontSize: 96,
        fontWeight: FontWeight.w800,
        color: primary,
        height: 1.0,
      );

  static TextStyle heroSubtext() => GoogleFonts.montserrat(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textMuted,
      );

  static TextStyle cardTitle() => GoogleFonts.montserrat(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: textDark,
      );

  static TextStyle cardSubtitle() => GoogleFonts.montserrat(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: textMuted,
      );

  static TextStyle footerText() => GoogleFonts.montserrat(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: secondary,
        letterSpacing: 0.5,
      );

  static TextStyle sectionHeader() => GoogleFonts.montserrat(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: textDark,
      );

  static TextStyle bodyText() => GoogleFonts.montserrat(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: textDark,
      );

  // Theme Data
  static ThemeData get theme => ThemeData(
        scaffoldBackgroundColor: background,
        primaryColor: primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          secondary: secondary,
          surface: background,
        ),
        fontFamily: GoogleFonts.montserrat().fontFamily,
        appBarTheme: AppBarTheme(
          backgroundColor: background,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textDark,
          ),
          iconTheme: const IconThemeData(color: textDark),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
          color: cardBg,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surfaceLight,
          border: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide.none,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: borderRadius),
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            textStyle: GoogleFonts.montserrat(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
}
