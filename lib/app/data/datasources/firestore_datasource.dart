import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/monthly_budget.dart';
import '../../domain/entities/category_budget.dart';
import '../models/expense_model.dart';
import '../models/category_model.dart';
import '../models/monthly_budget_model.dart';
import '../models/category_budget_model.dart';

class FirestoreDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection referansları
  CollectionReference get _expensesCollection => _firestore.collection('expenses');
  CollectionReference get _categoriesCollection => _firestore.collection('categories');
  CollectionReference get _monthlyBudgetsCollection => _firestore.collection('monthly_budgets');
  CollectionReference get _categoryBudgetsCollection => _firestore.collection('category_budgets');
  CollectionReference get _usersCollection => _firestore.collection('users');
  
  // ========== EXPENSE OPERATIONS ==========
  
  // Harcamaları getir
  Future<List<Expense>> getExpenses(String userId) async {
    try {
      final querySnapshot = await _expensesCollection
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ExpenseModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Harcamalar getirilemedi: $e');
    }
  }

  // Harcamaları canlı izle (snapshot akışı)
  Stream<List<Expense>> watchExpenses(String userId, {int? limit}) {
    try {
      print('watchExpenses çağrıldı - userId: $userId, limit: $limit');
      
      final query = _expensesCollection
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true);

      final limitedQuery = limit != null ? (query.limit(limit)) : query;

      return limitedQuery.snapshots().map((snapshot) {
        print('Firestore snapshot alındı - ${snapshot.docs.length} doküman');
        try {
          final expenses = snapshot.docs
              .map((doc) {
                print('Doküman işleniyor: ${doc.id}');
                return ExpenseModel.fromFirestore(doc).toEntity();
              })
              .toList();
          print('${expenses.length} harcama döndürülüyor');
          return expenses;
        } catch (e) {
          print('Doküman işleme hatası: $e');
          return <Expense>[];
        }
      }).handleError((error) {
        print('Stream hatası - DETAY: $error');
        print('Stream hatası - TIP: ${error.runtimeType}');
        if (error.toString().contains('permission-denied')) {
          print('Firestore izin hatası: Rules kontrolü gerekli');
        }
        if (error.toString().contains('failed-precondition')) {
          print('Index hatası: Firestore index eksik olabilir');
        }
        throw Exception('Harcamalar izlenemedi: $error');
      });
    } catch (e) {
      print('watchExpenses başlatma hatası - DETAY: $e');
      print('watchExpenses başlatma hatası - TIP: ${e.runtimeType}');
      return Stream.error(Exception('Harcamalar izlenemedi: $e'));
    }
  }
  
  // Tarih aralığına göre harcamaları getir
  Future<List<Expense>> getExpensesByDateRange(
    String userId, 
    DateTime startDate, 
    DateTime endDate
  ) async {
    try {
      final querySnapshot = await _expensesCollection
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('date', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ExpenseModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Tarih aralığı harcamaları getirilemedi: $e');
    }
  }
  
  // Kategoriye göre harcamaları getir
  Future<List<Expense>> getExpensesByCategory(String userId, String categoryId) async {
    try {
      final querySnapshot = await _expensesCollection
          .where('userId', isEqualTo: userId)
          .where('categoryId', isEqualTo: categoryId)
          .orderBy('date', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => ExpenseModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Kategori harcamaları getirilemedi: $e');
    }
  }
  
  // Harcama ekle
  Future<String> addExpense(Expense expense) async {
    try {
      final docRef = await _expensesCollection.add(
        ExpenseModel.fromEntity(expense).toFirestore()
      );
      return docRef.id;
    } catch (e) {
      throw Exception('Harcama eklenemedi: $e');
    }
  }
  
  // Harcama güncelle
  Future<void> updateExpense(Expense expense) async {
    try {
      await _expensesCollection.doc(expense.id).update(
        ExpenseModel.fromEntity(expense).toFirestore()
      );
    } catch (e) {
      throw Exception('Harcama güncellenemedi: $e');
    }
  }
  
  // Harcama ID ile getir
  Future<Expense?> getExpenseById(String id) async {
    try {
      final doc = await _expensesCollection.doc(id).get();
      if (doc.exists && doc.data() != null) {
        return ExpenseModel.fromFirestore(doc).toEntity();
      }
      return null;
    } catch (e) {
      throw Exception('Harcama getirilemedi: $e');
    }
  }
  
  // Harcama sil
  Future<void> deleteExpense(String id) async {
    try {
      await _expensesCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Harcama silinemedi: $e');
    }
  }
  
  // Toplam harcama hesapla
  Future<double> getTotalExpenses(String userId, DateTime startDate, DateTime endDate) async {
    try {
      final querySnapshot = await _expensesCollection
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();
      
      double total = 0.0;
      for (var doc in querySnapshot.docs) {
        total += (doc.data() as Map<String, dynamic>)['amount'] as double;
      }
      
      return total;
    } catch (e) {
      throw Exception('Toplam harcama hesaplanamadı: $e');
    }
  }
  
  // Kategori özeti hesapla
  Future<Map<String, double>> getExpensesByCategorySummary(
    String userId, 
    DateTime startDate, 
    DateTime endDate
  ) async {
    try {
      final querySnapshot = await _expensesCollection
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();
      
      Map<String, double> summary = {};
      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final categoryId = data['categoryId'] as String;
        final amount = data['amount'] as double;
        
        summary[categoryId] = (summary[categoryId] ?? 0.0) + amount;
      }
      
      return summary;
    } catch (e) {
      throw Exception('Kategori özeti hesaplanamadı: $e');
    }
  }
  
  // ========== CATEGORY OPERATIONS ==========
  
  // Kategorileri getir
  Future<List<Category>> getCategories(String userId) async {
    try {
      final querySnapshot = await _categoriesCollection
          .where('userId', isEqualTo: userId)
          .orderBy('name')
          .get();
      
      return querySnapshot.docs
          .map((doc) => CategoryModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Kategoriler getirilemedi: $e');
    }
  }
  
  // Varsayılan kategorileri getir
  Future<List<Category>> getDefaultCategories() async {
    try {
      final querySnapshot = await _categoriesCollection
          .where('isDefault', isEqualTo: true)
          .orderBy('name')
          .get();
      
      return querySnapshot.docs
          .map((doc) => CategoryModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Varsayılan kategoriler getirilemedi: $e');
    }
  }
  
  // Kategori ekle
  Future<String> addCategory(Category category) async {
    try {
      final docRef = await _categoriesCollection.add(
        CategoryModel.fromEntity(category).toFirestore()
      );
      return docRef.id;
    } catch (e) {
      throw Exception('Kategori eklenemedi: $e');
    }
  }
  
  // Kategori güncelle
  Future<void> updateCategory(Category category) async {
    try {
      await _categoriesCollection.doc(category.id).update(
        CategoryModel.fromEntity(category).toFirestore()
      );
    } catch (e) {
      throw Exception('Kategori güncellenemedi: $e');
    }
  }
  
  // Kategori sil
  Future<void> deleteCategory(String id) async {
    try {
      await _categoriesCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Kategori silinemedi: $e');
    }
  }
  
  // ========== BUDGET OPERATIONS ==========
  
  // Aylık bütçe getir
  Future<MonthlyBudget?> getMonthlyBudget(String userId, int year, int month) async {
    try {
      final querySnapshot = await _monthlyBudgetsCollection
          .where('userId', isEqualTo: userId)
          .where('year', isEqualTo: year)
          .where('month', isEqualTo: month)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isEmpty) return null;
      
      return MonthlyBudgetModel.fromFirestore(querySnapshot.docs.first).toEntity();
    } catch (e) {
      throw Exception('Aylık bütçe getirilemedi: $e');
    }
  }
  
  // Yıllık bütçeleri getir
  Future<List<MonthlyBudget>> getMonthlyBudgets(String userId, int year) async {
    try {
      print('getMonthlyBudgets: Querying for userId=$userId, year=$year');
      
      final querySnapshot = await _monthlyBudgetsCollection
          .where('userId', isEqualTo: userId)
          .where('year', isEqualTo: year)
          .orderBy('month')
          .get();
      
      print('getMonthlyBudgets: Found ${querySnapshot.docs.length} documents');
      
      final budgets = querySnapshot.docs
          .map((doc) {
            print('getMonthlyBudgets: Processing doc ${doc.id}');
            return MonthlyBudgetModel.fromFirestore(doc).toEntity();
          })
          .toList();
      
      print('getMonthlyBudgets: Successfully converted ${budgets.length} budgets');
      return budgets;
    } catch (e) {
      print('getMonthlyBudgets: Error - $e');
      print('getMonthlyBudgets: Error type - ${e.runtimeType}');
      if (e.toString().contains('permission-denied')) {
        print('getMonthlyBudgets: Permission denied - check Firestore rules');
      }
      if (e.toString().contains('failed-precondition')) {
        print('getMonthlyBudgets: Index error - check Firestore indexes');
      }
      throw Exception('Yıllık bütçeler getirilemedi: $e');
    }
  }
  
  // Aylık bütçe ekle
  Future<String> addMonthlyBudget(MonthlyBudget budget) async {
    try {
      final docRef = await _monthlyBudgetsCollection.add(
        MonthlyBudgetModel.fromEntity(budget).toFirestore()
      );
      return docRef.id;
    } catch (e) {
      throw Exception('Aylık bütçe eklenemedi: $e');
    }
  }
  
  // Aylık bütçe güncelle
  Future<void> updateMonthlyBudget(MonthlyBudget budget) async {
    try {
      await _monthlyBudgetsCollection.doc(budget.id).update(
        MonthlyBudgetModel.fromEntity(budget).toFirestore()
      );
    } catch (e) {
      throw Exception('Aylık bütçe güncellenemedi: $e');
    }
  }
  
  // Aylık bütçe sil
  Future<void> deleteMonthlyBudget(String id) async {
    try {
      await _monthlyBudgetsCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Aylık bütçe silinemedi: $e');
    }
  }
  
  // ========== CATEGORY BUDGET OPERATIONS ==========
  
  // Kategori bütçesi getir
  Future<CategoryBudget?> getCategoryBudget(String userId, String categoryId, int year, int month) async {
    try {
      final querySnapshot = await _categoryBudgetsCollection
          .where('userId', isEqualTo: userId)
          .where('categoryId', isEqualTo: categoryId)
          .where('year', isEqualTo: year)
          .where('month', isEqualTo: month)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isEmpty) return null;
      
      return CategoryBudgetModel.fromFirestore(querySnapshot.docs.first).toEntity();
    } catch (e) {
      throw Exception('Kategori bütçesi getirilemedi: $e');
    }
  }
  
  // Aylık kategori bütçelerini getir
  Future<List<CategoryBudget>> getCategoryBudgets(String userId, int year, int month) async {
    try {
      final querySnapshot = await _categoryBudgetsCollection
          .where('userId', isEqualTo: userId)
          .where('year', isEqualTo: year)
          .where('month', isEqualTo: month)
          .get();
      
      return querySnapshot.docs
          .map((doc) => CategoryBudgetModel.fromFirestore(doc).toEntity())
          .toList();
    } catch (e) {
      throw Exception('Kategori bütçeleri getirilemedi: $e');
    }
  }
  
  // Kategori bütçesi ekle
  Future<String> addCategoryBudget(CategoryBudget budget) async {
    try {
      final docRef = await _categoryBudgetsCollection.add(
        CategoryBudgetModel.fromEntity(budget).toFirestore()
      );
      return docRef.id;
    } catch (e) {
      throw Exception('Kategori bütçesi eklenemedi: $e');
    }
  }
  
  // Kategori bütçesi güncelle
  Future<void> updateCategoryBudget(CategoryBudget budget) async {
    try {
      await _categoryBudgetsCollection.doc(budget.id).update(
        CategoryBudgetModel.fromEntity(budget).toFirestore()
      );
    } catch (e) {
      throw Exception('Kategori bütçesi güncellenemedi: $e');
    }
  }
  
  // Kategori bütçesi sil
  Future<void> deleteCategoryBudget(String id) async {
    try {
      await _categoryBudgetsCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Kategori bütçesi silinemedi: $e');
    }
  }
}
