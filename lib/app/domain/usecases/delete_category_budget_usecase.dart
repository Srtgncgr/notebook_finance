import '../repositories/category_budget_repository.dart';

class DeleteCategoryBudgetUseCase {
  final CategoryBudgetRepository _repository;

  const DeleteCategoryBudgetUseCase(this._repository);

  Future<void> call(String id) async {
    if (id.isEmpty) {
      throw Exception('Geçersiz bütçe ID');
    }
    await _repository.deleteCategoryBudget(id);
  }
}


