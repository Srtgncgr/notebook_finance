import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class UpdateExpenseUseCase {
  final ExpenseRepository _repository;

  const UpdateExpenseUseCase(this._repository);

  Future<void> call(Expense expense) async {
    // Business logic validations
    if (expense.id.isEmpty) {
      throw Exception('Harcama ID boş olamaz');
    }
    
    if (expense.title.trim().isEmpty) {
      throw Exception('Harcama başlığı boş olamaz');
    }
    
    if (expense.amount <= 0) {
      throw Exception('Harcama tutarı sıfırdan büyük olmalıdır');
    }
    
    if (expense.categoryId.isEmpty) {
      throw Exception('Kategori seçilmelidir');
    }
    
    if (expense.description.trim().isEmpty) {
      throw Exception('Harcama açıklaması boş olamaz');
    }
    
    if (expense.currency.isEmpty) {
      throw Exception('Para birimi seçilmelidir');
    }
    
    if (expense.userId.isEmpty) {
      throw Exception('Kullanıcı ID boş olamaz');
    }

    // Check if expense exists
    final existingExpense = await _repository.getExpenseById(expense.id);
    if (existingExpense == null) {
      throw Exception('Harcama bulunamadı');
    }

    // Update expense
    await _repository.updateExpense(expense);
  }
}
