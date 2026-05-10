import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kBg      = Color(0xFF060D1A);
const kSurface = Color(0xFF0F172A);
const kCard    = Color(0xFF111827);
const kBorder  = Color(0xFF1E293B);
const kPrimary = Color(0xFF10B981);
const kCyan    = Color(0xFF06B6D4);
const kPurple  = Color(0xFF8B5CF6);
const kGold    = Color(0xFFF59E0B);
const kDanger  = Color(0xFFEF4444);
const kText    = Colors.white;
const kMuted   = Color(0xFF64748B);
const kSubtle  = Color(0xFF94A3B8);

ThemeData buildTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBg,
    primaryColor: kPrimary,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
    colorScheme: const ColorScheme.dark(
      primary: kPrimary,
      secondary: kCyan,
      surface: kSurface,
    ),
  );
}
