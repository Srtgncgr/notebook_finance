import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/monthly_budget.dart';
import '../../domain/repositories/budget_repository.dart';

// Budget Repository Provider (will be implemented later)
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  throw UnimplementedError('BudgetRepository implementation needed');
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
