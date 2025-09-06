class Expense {
  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final String description;
  final DateTime date;
  final String currency;
  final String userId;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.description,
    required this.date,
    required this.currency,
    required this.userId,
  });

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    String? categoryId,
    String? description,
    DateTime? date,
    String? currency,
    String? userId,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      date: date ?? this.date,
      currency: currency ?? this.currency,
      userId: userId ?? this.userId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Expense &&
        other.id == id &&
        other.title == title &&
        other.amount == amount &&
        other.categoryId == categoryId &&
        other.description == description &&
        other.date == date &&
        other.currency == currency &&
        other.userId == userId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        amount.hashCode ^
        categoryId.hashCode ^
        description.hashCode ^
        date.hashCode ^
        currency.hashCode ^
        userId.hashCode;
  }

  @override
  String toString() {
    return 'Expense(id: $id, title: $title, amount: $amount, categoryId: $categoryId, description: $description, date: $date, currency: $currency, userId: $userId)';
  }
}
