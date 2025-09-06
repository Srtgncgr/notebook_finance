import '../constants/app_assets.dart';

class IconManager {
  // Kategori ikonları
  static const Map<String, String> categoryIcons = {
    'food': AppAssets.foodIcon,
    'transport': AppAssets.transportIcon,
    'shopping': AppAssets.shoppingIcon,
    'entertainment': AppAssets.entertainmentIcon,
    'health': AppAssets.healthIcon,
    'education': AppAssets.educationIcon,
    'travel': AppAssets.travelIcon,
    'bills': AppAssets.billsIcon,
    'other': AppAssets.otherIcon,
  };
  
  // Varsayılan kategori ikonları
  static const List<Map<String, String>> defaultCategoryIcons = [
    {'name': 'Yemek', 'icon': AppAssets.foodIcon, 'key': 'food'},
    {'name': 'Ulaşım', 'icon': AppAssets.transportIcon, 'key': 'transport'},
    {'name': 'Alışveriş', 'icon': AppAssets.shoppingIcon, 'key': 'shopping'},
    {'name': 'Eğlence', 'icon': AppAssets.entertainmentIcon, 'key': 'entertainment'},
    {'name': 'Sağlık', 'icon': AppAssets.healthIcon, 'key': 'health'},
    {'name': 'Eğitim', 'icon': AppAssets.educationIcon, 'key': 'education'},
    {'name': 'Seyahat', 'icon': AppAssets.travelIcon, 'key': 'travel'},
    {'name': 'Faturalar', 'icon': AppAssets.billsIcon, 'key': 'bills'},
    {'name': 'Diğer', 'icon': AppAssets.otherIcon, 'key': 'other'},
  ];
  
  // Kategori ikonu al
  static String getCategoryIcon(String categoryKey) {
    return categoryIcons[categoryKey] ?? AppAssets.otherIcon;
  }
  
  // Kategori adı al
  static String getCategoryName(String categoryKey) {
    final category = defaultCategoryIcons.firstWhere(
      (cat) => cat['key'] == categoryKey,
      orElse: () => {'name': 'Diğer', 'icon': AppAssets.otherIcon, 'key': 'other'},
    );
    return category['name']!;
  }
  
  // Tüm kategori ikonları
  static List<Map<String, String>> getAllCategoryIcons() {
    return List.from(defaultCategoryIcons);
  }
  
  // Kategori arama
  static List<Map<String, String>> searchCategoryIcons(String query) {
    if (query.isEmpty) return getAllCategoryIcons();
    
    return defaultCategoryIcons.where((category) {
      return category['name']!.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }
}
