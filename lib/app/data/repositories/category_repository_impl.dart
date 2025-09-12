import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/firestore_datasource.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  final FirestoreDataSource _dataSource;

  const CategoryRepositoryImpl(this._dataSource);

  @override
  Future<List<Category>> getCategories(String userId) async {
    return await _dataSource.getCategories(userId);
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    try {
      final categories = await _dataSource.getCategories('');
      return categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<String> addCategory(Category category) async {
    return await _dataSource.addCategory(category);
  }

  @override
  Future<void> updateCategory(Category category) async {
    await _dataSource.updateCategory(category);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _dataSource.deleteCategory(id);
  }

  @override
  Future<List<Category>> getDefaultCategories() async {
    return await _dataSource.getDefaultCategories();
  }
}
