import 'package:flutter/services.dart';
import '../constants/app_assets.dart';

class AssetLoader {
  // Font yükleme - Google Fonts kullanıldığı için gerekli değil
  static Future<void> loadFonts() async {
    // Google Fonts kullanıldığı için font yükleme gerekmiyor
    print('Google Fonts kullanıldığı için font yükleme atlandı');
  }
  
  // Gerekli asset'leri önceden yükle
  static Future<void> preloadAssets() async {
    try {
      // Kritik görselleri önceden yükle
      await rootBundle.load(AppAssets.logo);
      await rootBundle.load(AppAssets.splashBackground);
      await rootBundle.load(AppAssets.notebookTexture);
      await rootBundle.load(AppAssets.paperTexture);
      
      // Kritik ikonları önceden yükle
      await rootBundle.load(AppAssets.homeIcon);
      await rootBundle.load(AppAssets.addIcon);
      await rootBundle.load(AppAssets.settingsIcon);
      await rootBundle.load(AppAssets.profileIcon);
      
      print('Asset\'ler başarıyla önceden yüklendi');
    } catch (e) {
      print('Asset önceden yükleme hatası: $e');
    }
  }
  
  // Ses dosyalarını önceden yükle
  static Future<void> preloadSounds() async {
    try {
      // Kritik sesleri önceden yükle
      await rootBundle.load(AppAssets.buttonClickSound);
      await rootBundle.load(AppAssets.successSound);
      await rootBundle.load(AppAssets.errorSound);
      await rootBundle.load(AppAssets.notificationSound);
      
      print('Ses dosyaları başarıyla önceden yüklendi');
    } catch (e) {
      print('Ses önceden yükleme hatası: $e');
    }
  }
  
  // Tüm asset'leri yükle
  static Future<void> loadAllAssets() async {
    await Future.wait([
      loadFonts(),
      preloadAssets(),
      preloadSounds(),
    ]);
  }
}
