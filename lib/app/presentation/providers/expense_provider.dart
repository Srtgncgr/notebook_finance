import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';

// Expense Repository Provider (will be implemented later)
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  throw UnimplementedError('ExpenseRepository implementation needed');
});

// Expenses List Provider
final expensesProvider = FutureProvider.family<List<Expense>, String>((ref, userId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  return await repository.getExpenses(userId);
});

// Expenses by Date Range Provider
final expensesByDateRangeProvider = FutureProvider.family<List<Expense>, ({String userId, DateTime startDate, DateTime endDate})>((ref, params) async {
  final repository = ref.watch(expenseRepositoryProvider);
  return await repository.getExpensesByDateRange(params.userId, params.startDate, params.endDate);
});

// Expenses by Category Provider
final expensesByCategoryProvider = FutureProvider.family<List<Expense>, ({String userId, String categoryId})>((ref, params) async {
  final repository = ref.watch(expenseRepositoryProvider);
  return await repository.getExpensesByCategory(params.userId, params.categoryId);
});

// Total Expenses Provider
final totalExpensesProvider = FutureProvider.family<double, ({String userId, DateTime startDate, DateTime endDate})>((ref, params) async {
  final repository = ref.watch(expenseRepositoryProvider);
  return await repository.getTotalExpenses(params.userId, params.startDate, params.endDate);
});

// Expenses by Category Summary Provider
final expensesByCategorySummaryProvider = FutureProvider.family<Map<String, double>, ({String userId, DateTime startDate, DateTime endDate})>((ref, params) async {
  final repository = ref.watch(expenseRepositoryProvider);
  return await repository.getExpensesByCategorySummary(params.userId, params.startDate, params.endDate);
});

// Selected Expense Provider
final selectedExpenseProvider = StateProvider<Expense?>((ref) => null);

// Is Loading Provider
final expenseLoadingProvider = StateProvider<bool>((ref) => false);

// Error Message Provider
final expenseErrorProvider = StateProvider<String?>((ref) => null);
