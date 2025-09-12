import '../repositories/budget_repository.dart';

class DeleteMonthlyBudgetUseCase {
  final BudgetRepository _repository;

  const DeleteMonthlyBudgetUseCase(this._repository);

  Future<void> call(String id) async {
    if (id.isEmpty) {
      throw Exception('Bütçe ID boş olamaz');
    }

    // Check if budget exists
    // Note: We need to get budget by ID first, but current repository doesn't have this method
    // For now, we'll proceed with deletion and let Firestore handle the error if budget doesn't exist

    // Delete budget
    await _repository.deleteMonthlyBudget(id);
  }
}
