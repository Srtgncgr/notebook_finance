import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/datasources/firestore_datasource.dart';
import 'expense_provider.dart';

// Settings Repository Provider
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final dataSource = ref.watch(firestoreDataSourceProvider);
  return SettingsRepositoryImpl();
});

// Settings Provider
final settingsProvider = FutureProvider.family<AppSettings, String>((ref, userId) async {
  final repository = ref.watch(settingsRepositoryProvider);
  return await repository.getOrCreateDefaultSettings(userId);
});

// Current Settings Provider
final currentSettingsProvider = StateProvider<AppSettings?>((ref) => null);

// Is Loading Provider
final settingsLoadingProvider = StateProvider<bool>((ref) => false);

// Error Message Provider
final settingsErrorProvider = StateProvider<String?>((ref) => null);
