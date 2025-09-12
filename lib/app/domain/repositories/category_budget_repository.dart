import '../entities/category_budget.dart';

abstract class CategoryBudgetRepository {
  Future<CategoryBudget?> getCategoryBudget(String userId, String categoryId, int year, int month);
  Future<String> addCategoryBudget(CategoryBudget budget);
  Future<void> updateCategoryBudget(CategoryBudget budget);
  Future<void> deleteCategoryBudget(String id);
  Future<List<CategoryBudget>> getCategoryBudgets(String userId, int year, int month);
}
