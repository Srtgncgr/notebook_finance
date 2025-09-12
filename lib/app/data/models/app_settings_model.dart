import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/app_settings.dart';

class AppSettingsModel {
  final String id;
  final String userId;
  final String baseCurrency;
  final String theme;
  final bool soundEnabled;
  final double soundVolume;
  final String language;
  final bool notificationsEnabled;
  final bool budgetAlertsEnabled;
  final double budgetAlertThreshold;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AppSettingsModel({
    required this.id,
    required this.userId,
    required this.baseCurrency,
    required this.theme,
    required this.soundEnabled,
    required this.soundVolume,
    required this.language,
    required this.notificationsEnabled,
    required this.budgetAlertsEnabled,
    required this.budgetAlertThreshold,
    required this.createdAt,
    required this.updatedAt,
  });

  // Entity'den Model'e dönüştür
  factory AppSettingsModel.fromEntity(AppSettings settings) {
    return AppSettingsModel(
      id: settings.id,
      userId: settings.userId,
      baseCurrency: settings.baseCurrency,
      theme: settings.theme,
      soundEnabled: settings.soundEnabled,
      soundVolume: settings.soundVolume,
      language: settings.language,
      notificationsEnabled: settings.notificationsEnabled,
      budgetAlertsEnabled: settings.budgetAlertsEnabled,
      budgetAlertThreshold: settings.budgetAlertThreshold,
      createdAt: settings.createdAt,
      updatedAt: settings.updatedAt,
    );
  }

  // Firestore'dan Model'e dönüştür
  factory AppSettingsModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppSettingsModel(
      id: doc.id,
      userId: data['userId'] as String,
      baseCurrency: data['baseCurrency'] as String,
      theme: data['theme'] as String,
      soundEnabled: data['soundEnabled'] as bool,
      soundVolume: (data['soundVolume'] as num).toDouble(),
      language: data['language'] as String,
      notificationsEnabled: data['notificationsEnabled'] as bool,
      budgetAlertsEnabled: data['budgetAlertsEnabled'] as bool,
      budgetAlertThreshold: (data['budgetAlertThreshold'] as num).toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Model'den Entity'e dönüştür
  AppSettings toEntity() {
    return AppSettings(
      id: id,
      userId: userId,
      baseCurrency: baseCurrency,
      theme: theme,
      soundEnabled: soundEnabled,
      soundVolume: soundVolume,
      language: language,
      notificationsEnabled: notificationsEnabled,
      budgetAlertsEnabled: budgetAlertsEnabled,
      budgetAlertThreshold: budgetAlertThreshold,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Model'den Firestore'a dönüştür
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'baseCurrency': baseCurrency,
      'theme': theme,
      'soundEnabled': soundEnabled,
      'soundVolume': soundVolume,
      'language': language,
      'notificationsEnabled': notificationsEnabled,
      'budgetAlertsEnabled': budgetAlertsEnabled,
      'budgetAlertThreshold': budgetAlertThreshold,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Kopyala
  AppSettingsModel copyWith({
    String? id,
    String? userId,
    String? baseCurrency,
    String? theme,
    bool? soundEnabled,
    double? soundVolume,
    String? language,
    bool? notificationsEnabled,
    bool? budgetAlertsEnabled,
    double? budgetAlertThreshold,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AppSettingsModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      theme: theme ?? this.theme,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      soundVolume: soundVolume ?? this.soundVolume,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
      budgetAlertThreshold: budgetAlertThreshold ?? this.budgetAlertThreshold,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettingsModel &&
        other.id == id &&
        other.userId == userId &&
        other.baseCurrency == baseCurrency &&
        other.theme == theme &&
        other.soundEnabled == soundEnabled &&
        other.soundVolume == soundVolume &&
        other.language == language &&
        other.notificationsEnabled == notificationsEnabled &&
        other.budgetAlertsEnabled == budgetAlertsEnabled &&
        other.budgetAlertThreshold == budgetAlertThreshold &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        baseCurrency.hashCode ^
        theme.hashCode ^
        soundEnabled.hashCode ^
        soundVolume.hashCode ^
        language.hashCode ^
        notificationsEnabled.hashCode ^
        budgetAlertsEnabled.hashCode ^
        budgetAlertThreshold.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'AppSettingsModel(id: $id, userId: $userId, baseCurrency: $baseCurrency, theme: $theme, soundEnabled: $soundEnabled, soundVolume: $soundVolume, language: $language, notificationsEnabled: $notificationsEnabled, budgetAlertsEnabled: $budgetAlertsEnabled, budgetAlertThreshold: $budgetAlertThreshold, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}
