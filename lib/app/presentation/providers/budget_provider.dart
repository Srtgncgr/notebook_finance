import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/monthly_budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../../data/repositories/budget_repository_impl.dart';
import '../../data/datasources/firestore_datasource.dart';
import 'expense_provider.dart';
import 'auth_provider.dart';

// Budget Repository Provider
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final dataSource = ref.watch(firestoreDataSourceProvider);
  return BudgetRepositoryImpl(dataSource);
});

// Monthly Budget Provider
final monthlyBudgetProvider = FutureProvider.family<MonthlyBudget?, ({String userId, int year, int month})>((ref, params) async {
  final repository = ref.watch(budgetRepositoryProvider);
  return await repository.getMonthlyBudget(params.userId, params.year, params.month);
});

// Monthly Budgets for Year Provider
final monthlyBudgetsForYearProvider = FutureProvider.family<List<MonthlyBudget>, ({String userId, int year})>((ref, params) async {
  final repository = ref.watch(budgetRepositoryProvider);
  return await repository.getMonthlyBudgets(params.userId, params.year);
});

// Selected Budget Provider
final selectedBudgetProvider = StateProvider<MonthlyBudget?>((ref) => null);

// Is Loading Provider
final budgetLoadingProvider = StateProvider<bool>((ref) => false);

// Error Message Provider
final budgetErrorProvider = StateProvider<String?>((ref) => null);

// Current Month Budgets Provider (for listing all budgets in current month)
final currentMonthBudgetsProvider = FutureProvider<List<MonthlyBudget>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    print('currentMonthBudgetsProvider: User is null');
    return [];
  }
  
  final now = DateTime.now();
  print('currentMonthBudgetsProvider: Fetching budgets for user ${user.uid}, year ${now.year}');
  
  try {
    final repository = ref.watch(budgetRepositoryProvider);
    final budgets = await repository.getMonthlyBudgets(user.uid, now.year);
    print('currentMonthBudgetsProvider: Found ${budgets.length} budgets');
    return budgets;
  } catch (e) {
    print('currentMonthBudgetsProvider: Error - $e');
    rethrow;
  }
});
