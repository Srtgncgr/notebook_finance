import 'package:flutter/services.dart';
import '../constants/app_assets.dart';

class AssetLoader {
  // Font yükleme
  static Future<void> loadFonts() async {
    try {
      // Inter font ailesi
      await rootBundle.load(AppAssets.interFont);
      await rootBundle.load(AppAssets.interBoldFont);
      await rootBundle.load(AppAssets.interSemiBoldFont);
      await rootBundle.load(AppAssets.interMediumFont);
      await rootBundle.load(AppAssets.interLightFont);
      
      // Patrick Hand font
      await rootBundle.load(AppAssets.patrickHandFont);
      
      print('Fontlar başarıyla yüklendi');
    } catch (e) {
      print('Font yükleme hatası: $e');
    }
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
