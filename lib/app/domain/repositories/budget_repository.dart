import '../entities/monthly_budget.dart';

abstract class BudgetRepository {
  Future<MonthlyBudget?> getMonthlyBudget(String userId, int year, int month);
  Future<String> addMonthlyBudget(MonthlyBudget budget);
  Future<void> updateMonthlyBudget(MonthlyBudget budget);
  Future<void> deleteMonthlyBudget(String id);
  Future<List<MonthlyBudget>> getMonthlyBudgets(String userId, int year);
}
