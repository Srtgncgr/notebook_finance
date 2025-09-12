import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/datasources/firestore_datasource.dart';
import 'expense_provider.dart';

// Category Repository Provider
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final dataSource = ref.watch(firestoreDataSourceProvider);
  return CategoryRepositoryImpl(dataSource);
});

// Categories List Provider
final categoriesProvider = FutureProvider.family<List<Category>, String>((ref, userId) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return await repository.getCategories(userId);
});

// Default Categories Provider
final defaultCategoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return await repository.getDefaultCategories();
});

// Selected Category Provider
final selectedCategoryProvider = StateProvider<Category?>((ref) => null);

// Is Loading Provider
final categoryLoadingProvider = StateProvider<bool>((ref) => false);

// Error Message Provider
final categoryErrorProvider = StateProvider<String?>((ref) => null);
