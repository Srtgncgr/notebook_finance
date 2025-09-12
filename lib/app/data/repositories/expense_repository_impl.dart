import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/firestore_datasource.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final FirestoreDataSource _dataSource;

  const ExpenseRepositoryImpl(this._dataSource);

  @override
  Future<List<Expense>> getExpenses(String userId) async {
    return await _dataSource.getExpenses(userId);
  }

  @override
  Stream<List<Expense>> watchExpenses(String userId, {int? limit}) {
    return _dataSource.watchExpenses(userId, limit: limit);
  }

  @override
  Future<List<Expense>> getExpensesByDateRange(
    String userId, 
    DateTime startDate, 
    DateTime endDate
  ) async {
    return await _dataSource.getExpensesByDateRange(userId, startDate, endDate);
  }

  @override
  Future<List<Expense>> getExpensesByCategory(String userId, String categoryId) async {
    return await _dataSource.getExpensesByCategory(userId, categoryId);
  }

  @override
  Future<Expense?> getExpenseById(String id) async {
    return await _dataSource.getExpenseById(id);
  }

  @override
  Future<String> addExpense(Expense expense) async {
    return await _dataSource.addExpense(expense);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    await _dataSource.updateExpense(expense);
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _dataSource.deleteExpense(id);
  }

  @override
  Future<double> getTotalExpenses(String userId, DateTime startDate, DateTime endDate) async {
    return await _dataSource.getTotalExpenses(userId, startDate, endDate);
  }

  @override
  Future<Map<String, double>> getExpensesByCategorySummary(
    String userId, 
    DateTime startDate, 
    DateTime endDate
  ) async {
    return await _dataSource.getExpensesByCategorySummary(userId, startDate, endDate);
  }
}
