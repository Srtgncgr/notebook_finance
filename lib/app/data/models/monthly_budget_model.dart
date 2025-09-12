import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/monthly_budget.dart';

class MonthlyBudgetModel {
  final String id;
  final int year;
  final int month;
  final double totalBudget;
  final String currency;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MonthlyBudgetModel({
    required this.id,
    required this.year,
    required this.month,
    required this.totalBudget,
    required this.currency,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  // Entity'den Model'e dönüştür
  factory MonthlyBudgetModel.fromEntity(MonthlyBudget budget) {
    return MonthlyBudgetModel(
      id: budget.id,
      year: budget.year,
      month: budget.month,
      totalBudget: budget.totalBudget,
      currency: budget.currency,
      userId: budget.userId,
      createdAt: budget.createdAt,
      updatedAt: budget.updatedAt,
    );
  }

  // Firestore'dan Model'e dönüştür
  factory MonthlyBudgetModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MonthlyBudgetModel(
      id: doc.id,
      year: data['year'] as int,
      month: data['month'] as int,
      totalBudget: (data['totalBudget'] as num).toDouble(),
      currency: data['currency'] as String,
      userId: data['userId'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Model'den Entity'e dönüştür
  MonthlyBudget toEntity() {
    return MonthlyBudget(
      id: id,
      year: year,
      month: month,
      totalBudget: totalBudget,
      currency: currency,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Model'den Firestore'a dönüştür
  Map<String, dynamic> toFirestore() {
    return {
      'year': year,
      'month': month,
      'totalBudget': totalBudget,
      'currency': currency,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Kopyala
  MonthlyBudgetModel copyWith({
    String? id,
    int? year,
    int? month,
    double? totalBudget,
    String? currency,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MonthlyBudgetModel(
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
    return other is MonthlyBudgetModel &&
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
    return 'MonthlyBudgetModel(id: $id, year: $year, month: $month, totalBudget: $totalBudget, currency: $currency, userId: $userId, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}
