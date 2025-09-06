import 'package:flutter/material.dart';

class AppColors {
  // Defter Teması Renk Paleti (designTıps.md'den)
  
  // Ana Renkler
  static const Color background = Color(0xFFF7F2E8); // Açık bej
  static const Color foreground = Color(0xFF2B2220); // Koyu kahverengi
  static const Color primary = Color(0xFFC98F2A); // Altın sarısı
  static const Color secondary = Color(0xFFF6EBD9); // Açık sarı
  
  // Durum Renkleri
  static const Color success = Color(0xFF93C47D); // Yeşil
  static const Color warning = Color(0xFFFFD166); // Sarı
  static const Color destructive = Color(0xFFD9534F); // Kırmızı
  
  // Kart ve Kenar Renkleri
  static const Color card = Color(0xFFFFFBF7); // Beyaz kart
  static const Color border = Color(0xFFE6DACC); // Kenar çizgisi
  
  // Ek Renkler
  static const Color surface = Color(0xFFF3E9DE); // Yüzey rengi
  static const Color onSurface = Color(0xFF2B2220); // Yüzey üzeri metin
  static const Color onPrimary = Color(0xFFFFFFFF); // Primary üzeri metin
  static const Color onSecondary = Color(0xFF2B2220); // Secondary üzeri metin
  
  // Şeffaflık Renkleri
  static const Color primaryWithOpacity = Color(0x80C98F2A); // %50 şeffaf primary
  static const Color backgroundWithOpacity = Color(0x80F7F2E8); // %50 şeffaf background
  
  // Gradient Renkleri
  static const List<Color> primaryGradient = [
    Color(0xFFC98F2A),
    Color(0xFFE6A847),
  ];
  
  static const List<Color> backgroundGradient = [
    Color(0xFFF7F2E8),
    Color(0xFFF3E9DE),
  ];
}
