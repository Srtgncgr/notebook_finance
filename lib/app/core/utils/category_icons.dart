import 'package:flutter/material.dart';

class CategoryIcons {
  static const Map<String, IconData> _categoryIcons = {
    'food': Icons.restaurant,
    'transport': Icons.directions_car,
    'shopping': Icons.shopping_bag,
    'entertainment': Icons.movie,
    'health': Icons.local_hospital,
    'education': Icons.school,
    'bills': Icons.receipt_long,
    'other': Icons.category,
  };

  static const Map<String, Color> _categoryColors = {
    'food': Color(0xFF27AE60),        // Yeşil
    'transport': Color(0xFF3498DB),   // Mavi
    'shopping': Color(0xFFE74C3C),    // Kırmızı
    'entertainment': Color(0xFF9B59B6), // Mor
    'health': Color(0xFFE67E22),      // Turuncu
    'education': Color(0xFFF1C40F),   // Parlak sarı
    'bills': Color(0xFF34495E),       // Koyu mavi
    'other': Color(0xFF95A5A6),       // Gri
  };

  static const Map<String, String> _categoryNames = {
    'food': 'Yemek',
    'transport': 'Ulaşım',
    'shopping': 'Alışveriş',
    'entertainment': 'Eğlence',
    'health': 'Sağlık',
    'education': 'Eğitim',
    'bills': 'Faturalar',
    'other': 'Diğer',
  };

  /// Kategori için icon döndürür
  static IconData getIcon(String categoryId) {
    return _categoryIcons[categoryId.toLowerCase()] ?? Icons.category;
  }

  /// Kategori için renk döndürür
  static Color getColor(String categoryId) {
    return _categoryColors[categoryId.toLowerCase()] ?? const Color(0xFFD3D3D3);
  }

  /// Kategori için Türkçe isim döndürür
  static String getName(String categoryId) {
    return _categoryNames[categoryId.toLowerCase()] ?? categoryId;
  }

  /// Kategori için icon widget oluşturur (renkli arka planla)
  static Widget buildIconWidget(String categoryId, {double size = 24, bool withBackground = true}) {
    final icon = getIcon(categoryId);
    const iconColor = Color(0xFF4B4439); // Standart ikon rengi
    
    if (!withBackground) {
      return Icon(
        icon,
        size: size,
        color: iconColor,
      );
    }

    return Container(
      width: size + 16,
      height: size + 16,
      decoration: BoxDecoration(
        color: const Color(0xFFEAD7BF), // "This month" kutusuyla aynı renk
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: iconColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Icon(
        icon,
        size: size,
        color: iconColor,
      ),
    );
  }

  /// Tüm kategorilerin listesini döndürür
  static List<String> getAllCategories() {
    return _categoryIcons.keys.toList();
  }
}
