import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/expense.dart';

class ExpenseModel {
  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final String description;
  final DateTime date;
  final String currency;
  final String userId;

  const ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.description,
    required this.date,
    required this.currency,
    required this.userId,
  });

  // Entity'den Model'e dönüştür
  factory ExpenseModel.fromEntity(Expense expense) {
    return ExpenseModel(
      id: expense.id,
      title: expense.title,
      amount: expense.amount,
      categoryId: expense.categoryId,
      description: expense.description,
      date: expense.date,
      currency: expense.currency,
      userId: expense.userId,
    );
  }

  // Firestore'dan Model'e dönüştür
  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExpenseModel(
      id: doc.id,
      title: data['title'] as String,
      amount: (data['amount'] as num).toDouble(),
      categoryId: data['categoryId'] as String,
      description: data['description'] as String,
      date: (data['date'] as Timestamp).toDate(),
      currency: data['currency'] as String,
      userId: data['userId'] as String,
    );
  }

  // Model'den Entity'e dönüştür
  Expense toEntity() {
    return Expense(
      id: id,
      title: title,
      amount: amount,
      categoryId: categoryId,
      description: description,
      date: date,
      currency: currency,
      userId: userId,
    );
  }

  // Model'den Firestore'a dönüştür
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'amount': amount,
      'categoryId': categoryId,
      'description': description,
      'date': Timestamp.fromDate(date),
      'currency': currency,
      'userId': userId,
    };
  }

  // Kopyala
  ExpenseModel copyWith({
    String? id,
    String? title,
    double? amount,
    String? categoryId,
    String? description,
    DateTime? date,
    String? currency,
    String? userId,
  }) {
    return ExpenseModel(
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
    return other is ExpenseModel &&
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
    return 'ExpenseModel(id: $id, title: $title, amount: $amount, categoryId: $categoryId, description: $description, date: $date, currency: $currency, userId: $userId)';
  }
}
