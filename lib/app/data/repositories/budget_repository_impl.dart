import '../../domain/entities/monthly_budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/firestore_datasource.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final FirestoreDataSource _dataSource;

  const BudgetRepositoryImpl(this._dataSource);

  @override
  Future<MonthlyBudget?> getMonthlyBudget(String userId, int year, int month) async {
    return await _dataSource.getMonthlyBudget(userId, year, month);
  }

  @override
  Future<String> addMonthlyBudget(MonthlyBudget budget) async {
    return await _dataSource.addMonthlyBudget(budget);
  }

  @override
  Future<void> updateMonthlyBudget(MonthlyBudget budget) async {
    await _dataSource.updateMonthlyBudget(budget);
  }

  @override
  Future<void> deleteMonthlyBudget(String id) async {
    await _dataSource.deleteMonthlyBudget(id);
  }

  @override
  Future<List<MonthlyBudget>> getMonthlyBudgets(String userId, int year) async {
    return await _dataSource.getMonthlyBudgets(userId, year);
  }
}
