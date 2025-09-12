import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/category_budget.dart';
import '../providers/expense_provider.dart';
import '../providers/category_budget_provider.dart';
import '../providers/auth_provider.dart';
import '../../core/utils/category_icons.dart';

class CategoryAnalytics {
  final String categoryId;
  final String categoryName;
  final double amount;
  final double percentage;
  final Color color;

  CategoryAnalytics({
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.percentage,
    required this.color,
  });
}

class AnalyticsData {
  final double thisMonthSpend;
  final double dailyAverage;
  final String topCategory;
  final double budgetUsed;
  final List<CategoryAnalytics> categorySplit;
  final List<WeeklyData> weeklyTrend;
  final List<CategoryAnalytics> topCategories;
  final List<double> last7Days;
  final double weeklyBudgetUsedPercent;

  AnalyticsData({
    required this.thisMonthSpend,
    required this.dailyAverage,
    required this.topCategory,
    required this.budgetUsed,
    required this.categorySplit,
    required this.weeklyTrend,
    required this.topCategories,
    required this.last7Days,
    required this.weeklyBudgetUsedPercent,
  });
}

class WeeklyData {
  final String week;
  final double amount;

  WeeklyData({
    required this.week,
    required this.amount,
  });
}

final analyticsProvider = StreamProvider<AnalyticsData>((ref) async* {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    throw Exception('Kullanıcı giriş yapmamış');
  }
  
  try {
    // Expenses stream'ini dinle
    await for (final expenses in ref.watch(expensesStreamProvider((userId: user.uid, limit: null)).stream)) {
      final categoryBudgets = await ref.watch(currentMonthCategoryBudgetsProvider.future);
      
      final now = DateTime.now();
      final currentMonth = now.month;
      final currentYear = now.year;
      
      // Bu ayın harcamalarını filtrele
      final thisMonthExpenses = (expenses as List<Expense>).where((expense) {
        return expense.date.month == currentMonth && expense.date.year == currentYear;
      }).toList();
      
      // Bu ayın toplam harcaması
      final thisMonthSpend = thisMonthExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
      
      // Günlük ortalama
      final daysInMonth = DateTime(currentYear, currentMonth + 1, 0).day;
      final dailyAverage = thisMonthSpend / daysInMonth;
      
      // Kategori bazlı harcamalar
      final Map<String, double> categoryAmounts = {};
      for (final expense in thisMonthExpenses) {
        categoryAmounts[expense.categoryId] = (categoryAmounts[expense.categoryId] ?? 0) + expense.amount;
      }
      
      // Kategori analizi
      final List<CategoryAnalytics> categorySplit = [];
      for (final entry in categoryAmounts.entries) {
        final percentage = thisMonthSpend > 0 ? (entry.value / thisMonthSpend) * 100 : 0;
        categorySplit.add(CategoryAnalytics(
          categoryId: entry.key,
          categoryName: CategoryIcons.getName(entry.key),
          amount: entry.value,
          percentage: percentage.toDouble(),
          color: CategoryIcons.getColor(entry.key),
        ));
      }
      
      // Yüzdeye göre sırala
      categorySplit.sort((a, b) => b.percentage.compareTo(a.percentage));
      
      // En yüksek kategori
      final topCategory = categorySplit.isNotEmpty ? categorySplit.first.categoryName : 'Yok';
      
      // Bütçe kullanımı
      double totalBudget = 0;
      for (final budget in categoryBudgets as List<CategoryBudget>) {
        if (budget.month == currentMonth && budget.year == currentYear) {
          totalBudget += budget.budgetAmount;
        }
      }
      final budgetUsed = totalBudget > 0 ? (thisMonthSpend / totalBudget) * 100 : 0;
      
      // Haftalık trend (her zaman 4 hafta: W1..W4)
      final List<WeeklyData> weeklyTrend = [];
      final monthStart = DateTime(currentYear, currentMonth, 1);
      final monthEnd = DateTime(currentYear, currentMonth + 1, 0);

      final List<List<int>> weekRanges = [
        [1, 7],
        [8, 14],
        [15, 21],
        [22, monthEnd.day],
      ];

      for (int i = 0; i < 4; i++) {
        final start = DateTime(currentYear, currentMonth, weekRanges[i][0]);
        final end = DateTime(currentYear, currentMonth, weekRanges[i][1]);

        final weekExpenses = thisMonthExpenses.where((expense) {
          final d = expense.date;
          return !d.isBefore(start) && !d.isAfter(end);
        }).toList();

        final weekAmount = weekExpenses.fold(0.0, (sum, expense) => sum + expense.amount);
        weeklyTrend.add(WeeklyData(
          week: 'W${i + 1}',
          amount: weekAmount,
        ));
      }

      // Son 7 gün trendi (günlük)
      final List<double> last7Days = [];
      for (int i = 6; i >= 0; i--) {
        final dayStart = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
        final dayEnd = dayStart.add(const Duration(days: 1));
        final dayAmount = (expenses as List<Expense>).where((expense) {
          final d = expense.date;
          return !d.isBefore(dayStart) && d.isBefore(dayEnd);
        }).fold<double>(0.0, (sum, e) => sum + e.amount);
        last7Days.add(dayAmount);
      }

      // Haftalık bütçe kullanım yüzdesi (toplam bütçe / 4 üzerinden)
      final weeklyBudget = totalBudget / 4.0;
      final weeklySpend = last7Days.fold(0.0, (s, v) => s + v);
      final weeklyBudgetUsedPercent = weeklyBudget > 0 ? (weeklySpend / weeklyBudget) * 100.0 : 0.0;
      
      // Top 5 kategoriler
      final topCategories = categorySplit.take(5).toList();
  
      yield AnalyticsData(
        thisMonthSpend: thisMonthSpend,
        dailyAverage: dailyAverage,
        topCategory: topCategory,
        budgetUsed: budgetUsed.toDouble(),
        categorySplit: categorySplit,
        weeklyTrend: weeklyTrend,
        topCategories: topCategories,
        last7Days: last7Days,
        weeklyBudgetUsedPercent: weeklyBudgetUsedPercent,
      );
    }
  } catch (e) {
    throw Exception('Analytics verileri yüklenemedi: $e');
  }
});
