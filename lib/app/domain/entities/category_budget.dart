class CategoryBudget {
  final String id;
  final String categoryId;
  final int year;
  final int month;
  final double budgetAmount;
  final String currency;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String resetCycle; // 'monthly' | 'weekly' | 'custom'
  final DateTime startDate;
  final DateTime endDate;
  final int? alertThresholdPercent; // 10..100
  final String? notes;
  final String? customCategoryName;

  const CategoryBudget({
    required this.id,
    required this.categoryId,
    required this.year,
    required this.month,
    required this.budgetAmount,
    required this.currency,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    required this.resetCycle,
    required this.startDate,
    required this.endDate,
    this.alertThresholdPercent,
    this.notes,
    this.customCategoryName,
  });

  CategoryBudget copyWith({
    String? id,
    String? categoryId,
    int? year,
    int? month,
    double? budgetAmount,
    String? currency,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? resetCycle,
    DateTime? startDate,
    DateTime? endDate,
    int? alertThresholdPercent,
    String? notes,
    String? customCategoryName,
  }) {
    return CategoryBudget(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      year: year ?? this.year,
      month: month ?? this.month,
      budgetAmount: budgetAmount ?? this.budgetAmount,
      currency: currency ?? this.currency,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resetCycle: resetCycle ?? this.resetCycle,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      alertThresholdPercent: alertThresholdPercent ?? this.alertThresholdPercent,
      notes: notes ?? this.notes,
      customCategoryName: customCategoryName ?? this.customCategoryName,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CategoryBudget &&
        other.id == id &&
        other.categoryId == categoryId &&
        other.year == year &&
        other.month == month &&
        other.budgetAmount == budgetAmount &&
        other.currency == currency &&
        other.userId == userId &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.resetCycle == resetCycle &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.alertThresholdPercent == alertThresholdPercent &&
        other.notes == notes &&
        other.customCategoryName == customCategoryName;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        categoryId.hashCode ^
        year.hashCode ^
        month.hashCode ^
        budgetAmount.hashCode ^
        currency.hashCode ^
        userId.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        resetCycle.hashCode ^
        startDate.hashCode ^
        endDate.hashCode ^
        (alertThresholdPercent?.hashCode ?? 0) ^
        (notes?.hashCode ?? 0) ^
        (customCategoryName?.hashCode ?? 0);
  }

  @override
  String toString() {
    return 'CategoryBudget(id: $id, categoryId: $categoryId, year: $year, month: $month, budgetAmount: $budgetAmount, currency: $currency, userId: $userId, createdAt: $createdAt, updatedAt: $updatedAt, resetCycle: $resetCycle, startDate: $startDate, endDate: $endDate, alertThresholdPercent: $alertThresholdPercent, notes: $notes, customCategoryName: $customCategoryName)';
  }
}
