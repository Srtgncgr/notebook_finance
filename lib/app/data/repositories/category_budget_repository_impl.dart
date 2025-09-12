import '../../domain/entities/category_budget.dart';
import '../../domain/repositories/category_budget_repository.dart';
import '../datasources/firestore_datasource.dart';

class CategoryBudgetRepositoryImpl implements CategoryBudgetRepository {
  final FirestoreDataSource _dataSource;

  const CategoryBudgetRepositoryImpl(this._dataSource);

  @override
  Future<CategoryBudget?> getCategoryBudget(String userId, String categoryId, int year, int month) async {
    return await _dataSource.getCategoryBudget(userId, categoryId, year, month);
  }

  @override
  Future<String> addCategoryBudget(CategoryBudget budget) async {
    return await _dataSource.addCategoryBudget(budget);
  }

  @override
  Future<void> updateCategoryBudget(CategoryBudget budget) async {
    await _dataSource.updateCategoryBudget(budget);
  }

  @override
  Future<void> deleteCategoryBudget(String id) async {
    await _dataSource.deleteCategoryBudget(id);
  }

  @override
  Future<List<CategoryBudget>> getCategoryBudgets(String userId, int year, int month) async {
    return await _dataSource.getCategoryBudgets(userId, year, month);
  }
}
