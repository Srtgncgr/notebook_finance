import '../repositories/expense_repository.dart';

class GetExpenseSummaryUseCase {
  final ExpenseRepository _repository;

  const GetExpenseSummaryUseCase(this._repository);

  Future<double> getTotalExpenses(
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

    return await _repository.getTotalExpenses(userId, startDate, endDate);
  }

  Future<Map<String, double>> getExpensesByCategorySummary(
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

    return await _repository.getExpensesByCategorySummary(userId, startDate, endDate);
  }

  Future<Map<String, dynamic>> getMonthlySummary(
    String userId, 
    int year, 
    int month
  ) async {
    if (userId.isEmpty) {
      throw Exception('Kullanıcı ID boş olamaz');
    }
    
    if (year < 2000 || year > 2100) {
      throw Exception('Geçersiz yıl');
    }
    
    if (month < 1 || month > 12) {
      throw Exception('Geçersiz ay');
    }

    // Calculate month start and end dates
    final startDate = DateTime(year, month, 1);
    final endDate = DateTime(year, month + 1, 0, 23, 59, 59);

    // Get total expenses and category summary
    final totalExpenses = await getTotalExpenses(userId, startDate, endDate);
    final categorySummary = await getExpensesByCategorySummary(userId, startDate, endDate);

    return {
      'totalExpenses': totalExpenses,
      'categorySummary': categorySummary,
      'expenseCount': categorySummary.values.fold(0.0, (sum, amount) => sum + amount).toInt(),
      'averageExpense': categorySummary.isNotEmpty ? totalExpenses / categorySummary.length : 0.0,
    };
  }
}
