import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/category_budget.dart';
import '../../domain/repositories/category_budget_repository.dart';
import '../../data/repositories/category_budget_repository_impl.dart';
import '../../data/datasources/firestore_datasource.dart';
import 'expense_provider.dart';
import 'auth_provider.dart';

// Category Budget Repository Provider
final categoryBudgetRepositoryProvider = Provider<CategoryBudgetRepository>((ref) {
  final dataSource = ref.watch(firestoreDataSourceProvider);
  return CategoryBudgetRepositoryImpl(dataSource);
});

// Current Month Category Budgets Provider
final currentMonthCategoryBudgetsProvider = FutureProvider<List<CategoryBudget>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return [];

  final now = DateTime.now();
  final repository = ref.watch(categoryBudgetRepositoryProvider);
  // Geçici: aylık kayıtlar için mevcut metod; weekly/custom kayıtları da içerir ama
  // UI tarafında tarih aralığı ile filtrelenecek. Gerekirse datasource genişletilir.
  return await repository.getCategoryBudgets(user.uid, now.year, now.month);
});

// Category Budget by Category Provider
final categoryBudgetByCategoryProvider = FutureProvider.family<CategoryBudget?, String>((ref, categoryId) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return null;
  
  final now = DateTime.now();
  final repository = ref.watch(categoryBudgetRepositoryProvider);
  return await repository.getCategoryBudget(user.uid, categoryId, now.year, now.month);
});
