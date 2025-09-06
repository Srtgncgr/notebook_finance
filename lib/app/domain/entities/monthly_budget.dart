class MonthlyBudget {
  final String id;
  final int year;
  final int month;
  final double totalBudget;
  final String currency;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MonthlyBudget({
    required this.id,
    required this.year,
    required this.month,
    required this.totalBudget,
    required this.currency,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  MonthlyBudget copyWith({
    String? id,
    int? year,
    int? month,
    double? totalBudget,
    String? currency,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MonthlyBudget(
      id: id ?? this.id,
      year: year ?? this.year,
      month: month ?? this.month,
      totalBudget: totalBudget ?? this.totalBudget,
      currency: currency ?? this.currency,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MonthlyBudget &&
        other.id == id &&
        other.year == year &&
        other.month == month &&
        other.totalBudget == totalBudget &&
        other.currency == currency &&
        other.userId == userId &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        year.hashCode ^
        month.hashCode ^
        totalBudget.hashCode ^
        currency.hashCode ^
        userId.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'MonthlyBudget(id: $id, year: $year, month: $month, totalBudget: $totalBudget, currency: $currency, userId: $userId, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}
