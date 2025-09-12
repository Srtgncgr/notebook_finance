import 'package:audioplayers/audioplayers.dart';
import '../constants/app_assets.dart';

class SoundManager {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _isSoundEnabled = true;
  static double _volume = 0.7;
  
  // Sound durumunu kontrol et
  static bool get isSoundEnabled => _isSoundEnabled;
  
  // Ses seviyesini al
  static double get volume => _volume;
  
  // Ses durumunu değiştir
  static void setSoundEnabled(bool enabled) {
    _isSoundEnabled = enabled;
  }
  
  // Ses seviyesini ayarla
  static void setVolume(double volume) {
    _volume = volume.clamp(0.0, 1.0);
  }
  
  // Ses çal
  static Future<void> playSound(String soundPath) async {
    if (!_isSoundEnabled) return;
    
    try {
      await _audioPlayer.setVolume(_volume);
      await _audioPlayer.play(AssetSource(soundPath));
    } catch (e) {
      print('Ses çalma hatası: $e');
    }
  }
  
  // Buton tıklama sesi
  static Future<void> playButtonClick() async {
    // Geçici olarak ses çalma devre dışı - ses dosyası yok
    // await playSound(AppAssets.buttonClickSound);
  }
  
  // Başarı sesi
  static Future<void> playSuccess() async {
    await playSound(AppAssets.successSound);
  }
  
  // Hata sesi
  static Future<void> playError() async {
    await playSound(AppAssets.errorSound);
  }
  
  // Bildirim sesi
  static Future<void> playNotification() async {
    await playSound(AppAssets.notificationSound);
  }
  
  // Kalem yazma sesi
  static Future<void> playPenWriting() async {
    await playSound(AppAssets.penWritingSound);
  }
  
  // Sayfa çevirme sesi
  static Future<void> playPageTurn() async {
    await playSound(AppAssets.pageTurnSound);
  }
  
  // Harcama ekleme sesi
  static Future<void> playAddExpense() async {
    await playSound(AppAssets.addExpenseSound);
  }
  
  // Harcama silme sesi
  static Future<void> playDeleteExpense() async {
    await playSound(AppAssets.deleteExpenseSound);
  }
  
  // Bütçe uyarı sesi
  static Future<void> playBudgetAlert() async {
    await playSound(AppAssets.budgetAlertSound);
  }
  
  // Ses durdur
  static Future<void> stopSound() async {
    await _audioPlayer.stop();
  }
  
  // Ses temizle
  static Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}
