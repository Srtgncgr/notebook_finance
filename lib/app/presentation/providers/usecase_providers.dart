import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/add_expense_usecase.dart';
import '../../domain/usecases/get_expenses_usecase.dart';
import '../../domain/usecases/update_expense_usecase.dart';
import '../../domain/usecases/delete_expense_usecase.dart';
import '../../domain/usecases/get_expense_summary_usecase.dart';
import '../../domain/usecases/add_category_usecase.dart';
import '../../domain/usecases/add_monthly_budget_usecase.dart';
import '../../domain/usecases/delete_monthly_budget_usecase.dart';
import '../../domain/usecases/update_monthly_budget_usecase.dart';
import '../../domain/usecases/add_category_budget_usecase.dart';
import '../../domain/usecases/update_category_budget_usecase.dart';
import '../../domain/usecases/delete_category_budget_usecase.dart';
import 'expense_provider.dart';
import 'category_provider.dart';
import 'budget_provider.dart';
import 'category_budget_provider.dart';

// Expense Use Cases
final addExpenseUseCaseProvider = Provider<AddExpenseUseCase>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return AddExpenseUseCase(repository);
});

final getExpensesUseCaseProvider = Provider<GetExpensesUseCase>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return GetExpensesUseCase(repository);
});

final updateExpenseUseCaseProvider = Provider<UpdateExpenseUseCase>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return UpdateExpenseUseCase(repository);
});

final deleteExpenseUseCaseProvider = Provider<DeleteExpenseUseCase>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return DeleteExpenseUseCase(repository);
});

final getExpenseSummaryUseCaseProvider = Provider<GetExpenseSummaryUseCase>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return GetExpenseSummaryUseCase(repository);
});

// Category Use Cases
final addCategoryUseCaseProvider = Provider<AddCategoryUseCase>((ref) {
  final repository = ref.watch(categoryRepositoryProvider);
  return AddCategoryUseCase(repository);
});

// Budget Use Cases
final addMonthlyBudgetUseCaseProvider = Provider<AddMonthlyBudgetUseCase>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return AddMonthlyBudgetUseCase(repository);
});

final deleteMonthlyBudgetUseCaseProvider = Provider<DeleteMonthlyBudgetUseCase>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return DeleteMonthlyBudgetUseCase(repository);
});

final updateMonthlyBudgetUseCaseProvider = Provider<UpdateMonthlyBudgetUseCase>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return UpdateMonthlyBudgetUseCase(repository);
});

// Category Budget Use Cases
final addCategoryBudgetUseCaseProvider = Provider<AddCategoryBudgetUseCase>((ref) {
  final repository = ref.watch(categoryBudgetRepositoryProvider);
  return AddCategoryBudgetUseCase(repository);
});

final updateCategoryBudgetUseCaseProvider = Provider<UpdateCategoryBudgetUseCase>((ref) {
  final repository = ref.watch(categoryBudgetRepositoryProvider);
  return UpdateCategoryBudgetUseCase(repository);
});

final deleteCategoryBudgetUseCaseProvider = Provider<DeleteCategoryBudgetUseCase>((ref) {
  final repository = ref.watch(categoryBudgetRepositoryProvider);
  return DeleteCategoryBudgetUseCase(repository);
});
