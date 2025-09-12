import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetExpensesUseCase {
  final ExpenseRepository _repository;

  const GetExpensesUseCase(this._repository);

  Future<List<Expense>> call(String userId) async {
    if (userId.isEmpty) {
      throw Exception('Kullanıcı ID boş olamaz');
    }

    return await _repository.getExpenses(userId);
  }

  Future<List<Expense>> getByDateRange(
    String userId, 
    DateTime startDate, 
    DateTime endDate
  ) async {
    if (userId.isEmpty) {
      throw Exception('Kullanıcı ID boş olamaz');
    }
    
    if (startDate.isAfter(endDate)) {
      throw Exception('Başlangıç tarihi bitiş tarihinden sonra olamaz');
    }

    return await _repository.getExpensesByDateRange(userId, startDate, endDate);
  }

  Future<List<Expense>> getByCategory(String userId, String categoryId) async {
    if (userId.isEmpty) {
      throw Exception('Kullanıcı ID boş olamaz');
    }
    
    if (categoryId.isEmpty) {
      throw Exception('Kategori ID boş olamaz');
    }

    return await _repository.getExpensesByCategory(userId, categoryId);
  }

  Future<Expense?> getById(String id) async {
    if (id.isEmpty) {
      throw Exception('Harcama ID boş olamaz');
    }

    return await _repository.getExpenseById(id);
  }
}
