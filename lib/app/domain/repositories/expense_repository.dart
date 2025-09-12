import '../entities/expense.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getExpenses(String userId);
  Stream<List<Expense>> watchExpenses(String userId, {int? limit});
  Future<List<Expense>> getExpensesByDateRange(String userId, DateTime startDate, DateTime endDate);
  Future<List<Expense>> getExpensesByCategory(String userId, String categoryId);
  Future<Expense?> getExpenseById(String id);
  Future<String> addExpense(Expense expense);
  Future<void> updateExpense(Expense expense);
  Future<void> deleteExpense(String id);
  Future<double> getTotalExpenses(String userId, DateTime startDate, DateTime endDate);
  Future<Map<String, double>> getExpensesByCategorySummary(String userId, DateTime startDate, DateTime endDate);
}
