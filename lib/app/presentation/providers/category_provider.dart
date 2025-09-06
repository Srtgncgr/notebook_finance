import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

// Category Repository Provider (will be implemented later)
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  throw UnimplementedError('CategoryRepository implementation needed');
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
