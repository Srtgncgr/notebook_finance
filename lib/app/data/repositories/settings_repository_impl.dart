import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../models/app_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  CollectionReference get _settingsCollection => _firestore.collection('app_settings');

  @override
  Future<AppSettings?> getSettings(String userId) async {
    try {
      final querySnapshot = await _settingsCollection
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isEmpty) return null;
      
      return AppSettingsModel.fromFirestore(querySnapshot.docs.first).toEntity();
    } catch (e) {
      throw Exception('Ayarlar getirilemedi: $e');
    }
  }

  @override
  Future<String> addSettings(AppSettings settings) async {
    try {
      final docRef = await _settingsCollection.add(
        AppSettingsModel.fromEntity(settings).toFirestore()
      );
      return docRef.id;
    } catch (e) {
      throw Exception('Ayarlar eklenemedi: $e');
    }
  }

  @override
  Future<void> updateSettings(AppSettings settings) async {
    try {
      await _settingsCollection.doc(settings.id).update(
        AppSettingsModel.fromEntity(settings).toFirestore()
      );
    } catch (e) {
      throw Exception('Ayarlar güncellenemedi: $e');
    }
  }

  @override
  Future<void> deleteSettings(String id) async {
    try {
      await _settingsCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Ayarlar silinemedi: $e');
    }
  }

  @override
  Future<AppSettings> getOrCreateDefaultSettings(String userId) async {
    try {
      // Önce mevcut ayarları kontrol et
      final existingSettings = await getSettings(userId);
      if (existingSettings != null) {
        return existingSettings;
      }

      // Varsayılan ayarları oluştur
      final defaultSettings = AppSettings.defaultSettings(userId);
      final settingsId = await addSettings(defaultSettings);
      
      return defaultSettings.copyWith(id: settingsId);
    } catch (e) {
      throw Exception('Varsayılan ayarlar oluşturulamadı: $e');
    }
  }
}
