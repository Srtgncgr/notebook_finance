class AppSettings {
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

  const AppSettings({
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

  AppSettings copyWith({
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
    return AppSettings(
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

  // Varsayılan ayarlar
  factory AppSettings.defaultSettings(String userId) {
    final now = DateTime.now();
    return AppSettings(
      id: '',
      userId: userId,
      baseCurrency: 'TRY',
      theme: 'light',
      soundEnabled: true,
      soundVolume: 0.7,
      language: 'tr',
      notificationsEnabled: true,
      budgetAlertsEnabled: true,
      budgetAlertThreshold: 0.8, // %80
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSettings &&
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
    return 'AppSettings(id: $id, userId: $userId, baseCurrency: $baseCurrency, theme: $theme, soundEnabled: $soundEnabled, soundVolume: $soundVolume, language: $language, notificationsEnabled: $notificationsEnabled, budgetAlertsEnabled: $budgetAlertsEnabled, budgetAlertThreshold: $budgetAlertThreshold, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}
