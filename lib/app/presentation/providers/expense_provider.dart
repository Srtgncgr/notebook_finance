import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../data/datasources/firestore_datasource.dart';
import 'auth_provider.dart';

// Firestore Data Source Provider
final firestoreDataSourceProvider = Provider<FirestoreDataSource>((ref) {
  return FirestoreDataSource();
});

// Expense Repository Provider
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final dataSource = ref.watch(firestoreDataSourceProvider);
  return ExpenseRepositoryImpl(dataSource);
});

// Expenses List Provider
final expensesProvider = FutureProvider.family<List<Expense>, String>((ref, userId) async {
  final repository = ref.watch(expenseRepositoryProvider);
  return await repository.getExpenses(userId);
});

// Expenses Stream Provider (canlı güncellenen liste)
final expensesStreamProvider = StreamProvider.family<List<Expense>, ({String userId, int? limit})>((ref, params) {
  final repository = ref.watch(expenseRepositoryProvider);
  return repository.watchExpenses(params.userId, limit: params.limit);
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

// All Expenses Provider (for current user)
final allExpensesProvider = StreamProvider<List<Expense>>((ref) {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) {
      if (user == null) {
        return Stream.value(<Expense>[]);
      }
      final repository = ref.watch(expenseRepositoryProvider);
      return repository.watchExpenses(user.uid);
    },
    loading: () => Stream.value(<Expense>[]),
    error: (_, __) => Stream.value(<Expense>[]),
  );
});
