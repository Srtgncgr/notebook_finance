import '../entities/app_settings.dart';

abstract class SettingsRepository {
  Future<AppSettings?> getSettings(String userId);
  Future<String> addSettings(AppSettings settings);
  Future<void> updateSettings(AppSettings settings);
  Future<void> deleteSettings(String id);
  Future<AppSettings> getOrCreateDefaultSettings(String userId);
}
