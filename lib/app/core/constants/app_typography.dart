import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  // Font Aileleri
  static const String primaryFont = 'Inter';
  static const String titleFont = 'Patrick Hand';
  
  // Başlık Stilleri
  static TextStyle get h1 => GoogleFonts.patrickHand(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: const Color(0xFF2B2220),
    height: 1.2,
  );
  
  static TextStyle get h2 => GoogleFonts.patrickHand(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: const Color(0xFF2B2220),
    height: 1.3,
  );
  
  static TextStyle get h3 => GoogleFonts.patrickHand(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: const Color(0xFF2B2220),
    height: 1.3,
  );
  
  static TextStyle get h4 => GoogleFonts.patrickHand(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: const Color(0xFF2B2220),
    height: 1.4,
  );
  
  static TextStyle get h5 => GoogleFonts.patrickHand(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: const Color(0xFF2B2220),
    height: 1.4,
  );
  
  static TextStyle get h6 => GoogleFonts.patrickHand(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: const Color(0xFF2B2220),
    height: 1.4,
  );
  
  // Gövde Metin Stilleri
  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: const Color(0xFF2B2220),
    height: 1.5,
  );
  
  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: const Color(0xFF2B2220),
    height: 1.5,
  );
  
  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: const Color(0xFF2B2220),
    height: 1.4,
  );
  
  // Özel Stiller
  static TextStyle get button => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
  );
  
  static TextStyle get caption => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: const Color(0xFF6B6B6B),
    height: 1.3,
  );
  
  static TextStyle get overline => GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: const Color(0xFF6B6B6B),
    height: 1.2,
    letterSpacing: 1.5,
  );
  
  // Defter Teması Özel Stiller
  static TextStyle get notebookTitle => GoogleFonts.patrickHand(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: const Color(0xFFC98F2A),
    height: 1.2,
  );
  
  static TextStyle get notebookSubtitle => GoogleFonts.patrickHand(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: const Color(0xFF2B2220),
    height: 1.3,
  );
  
  static TextStyle get notebookBody => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: const Color(0xFF2B2220),
    height: 1.6,
  );
  
  static TextStyle get notebookCaption => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: const Color(0xFF6B6B6B),
    height: 1.4,
    fontStyle: FontStyle.italic,
  );
}
