import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/category_budget.dart';

class CategoryBudgetModel {
  final String id;
  final String categoryId;
  final int year;
  final int month;
  final double budgetAmount;
  final String currency;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String resetCycle;
  final DateTime startDate;
  final DateTime endDate;
  final int? alertThresholdPercent;
  final String? notes;
  final String? customCategoryName;

  const CategoryBudgetModel({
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

  // Entity'den Model'e dönüştür
  factory CategoryBudgetModel.fromEntity(CategoryBudget budget) {
    return CategoryBudgetModel(
      id: budget.id,
      categoryId: budget.categoryId,
      year: budget.year,
      month: budget.month,
      budgetAmount: budget.budgetAmount,
      currency: budget.currency,
      userId: budget.userId,
      createdAt: budget.createdAt,
      updatedAt: budget.updatedAt,
      resetCycle: budget.resetCycle,
      startDate: budget.startDate,
      endDate: budget.endDate,
      alertThresholdPercent: budget.alertThresholdPercent,
      notes: budget.notes,
      customCategoryName: budget.customCategoryName,
    );
  }

  // Firestore'dan Model'e dönüştür
  factory CategoryBudgetModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CategoryBudgetModel(
      id: doc.id,
      categoryId: data['categoryId'] as String,
      year: data['year'] as int,
      month: data['month'] as int,
      budgetAmount: (data['budgetAmount'] as num).toDouble(),
      currency: data['currency'] as String,
      userId: data['userId'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      resetCycle: data['resetCycle'] as String? ?? 'monthly',
      startDate: (data['startDate'] as Timestamp?)?.toDate() ?? DateTime(data['year'] as int, data['month'] as int, 1),
      endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime(data['year'] as int, (data['month'] as int) + 1, 0),
      alertThresholdPercent: (data['alertThresholdPercent'] as num?)?.toInt(),
      notes: data['notes'] as String?,
      customCategoryName: data['customCategoryName'] as String?,
    );
  }

  // Model'den Entity'e dönüştür
  CategoryBudget toEntity() {
    return CategoryBudget(
      id: id,
      categoryId: categoryId,
      year: year,
      month: month,
      budgetAmount: budgetAmount,
      currency: currency,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      resetCycle: resetCycle,
      startDate: startDate,
      endDate: endDate,
      alertThresholdPercent: alertThresholdPercent,
      notes: notes,
      customCategoryName: customCategoryName,
    );
  }

  // Model'den Firestore'a dönüştür
  Map<String, dynamic> toFirestore() {
    return {
      'categoryId': categoryId,
      'year': year,
      'month': month,
      'budgetAmount': budgetAmount,
      'currency': currency,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'resetCycle': resetCycle,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      if (alertThresholdPercent != null) 'alertThresholdPercent': alertThresholdPercent,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      if (customCategoryName != null && customCategoryName!.isNotEmpty) 'customCategoryName': customCategoryName,
    };
  }
}
