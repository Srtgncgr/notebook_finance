import '../repositories/expense_repository.dart';

class DeleteExpenseUseCase {
  final ExpenseRepository _repository;

  const DeleteExpenseUseCase(this._repository);

  Future<void> call(String id) async {
    if (id.isEmpty) {
      throw Exception('Harcama ID boş olamaz');
    }

    // Check if expense exists
    final existingExpense = await _repository.getExpenseById(id);
    if (existingExpense == null) {
      throw Exception('Harcama bulunamadı');
    }

    // Delete expense
    await _repository.deleteExpense(id);
  }
}
