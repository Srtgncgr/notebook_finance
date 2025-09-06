import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> getCategories(String userId);
  Future<Category?> getCategoryById(String id);
  Future<String> addCategory(Category category);
  Future<void> updateCategory(Category category);
  Future<void> deleteCategory(String id);
  Future<List<Category>> getDefaultCategories();
}
