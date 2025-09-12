import '../entities/category_budget.dart';
import '../repositories/category_budget_repository.dart';

class UpdateCategoryBudgetUseCase {
  final CategoryBudgetRepository _repository;

  const UpdateCategoryBudgetUseCase(this._repository);

  Future<void> call(CategoryBudget budget) async {
    if (!budget.endDate.isAfter(budget.startDate)) {
      throw Exception('Bitiş tarihi başlangıç tarihinden sonra olmalıdır');
    }

    // Aynı kullanıcı/kategori/yıl/ay için başka bir kayıt var mı kontrol et
    final existing = await _repository.getCategoryBudget(
      budget.userId,
      budget.categoryId,
      budget.year,
      budget.month,
    );
    if (existing != null && existing.id != budget.id) {
      throw Exception('Bu kategori için bu ay zaten bir bütçe mevcut');
    }

    await _repository.updateCategoryBudget(
      budget.copyWith(updatedAt: DateTime.now()),
    );
  }
}


