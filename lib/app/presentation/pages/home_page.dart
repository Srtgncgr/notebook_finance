import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/utils/category_icons.dart';
import '../widgets/notebook_app_bar.dart';
import '../widgets/notebook_bottom_nav.dart';
import '../widgets/notebook_card.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../../data/services/auth_service.dart';
import '../../domain/entities/expense.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_routes.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: NotebookAppBar(
        title: 'Notebook Finance',
        showBackButton: false,
        centerTitle: false,
        foregroundColor: const Color(0xFF706A5F),
        backgroundColor: const Color(0xFFFFF1E3),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              LucideIcons.bell,
              color: AppColors.foreground,
              size: AppDimensions.iconMD,
            ),
            onSelected: (value) async {
              if (value == 'logout') {
                final authService = ref.read(authServiceProvider);
                await authService.signOut();
                if (context.mounted) {
                  context.go(AppRoutes.login);
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text('Çıkış Yap'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: AppDimensions.paddingMD),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.backgroundGradient,
          ),
        ),
        child: Stack(
          children: [
            // Ruled paper: horizontal lines + left margin line
            Positioned.fill(
              child: CustomPaint(
                painter: _RuledPaperPainter(),
              ),
            ),
            SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQuickBalanceCard(),
              const SizedBox(height: AppDimensions.paddingMD),
              _buildActionButtonsRow(context),
              const SizedBox(height: AppDimensions.paddingLG),
                  Consumer(
                    builder: (context, ref, _) {
                      return _buildLatestExpensesList(context, ref);
                    },
                  ),
              const SizedBox(height: AppDimensions.paddingLG),
              _buildOverviewPanel(),
              const SizedBox(height: AppDimensions.paddingXL),
            ],
          ),
        ),
          ],
        ),
      ),
      bottomNavigationBar: Consumer(
        builder: (context, ref, child) {
          final authState = ref.watch(authStateProvider);
          final isLoggedIn = authState.when(
            data: (user) => user != null,
            loading: () => false,
            error: (_, __) => false,
          );

          return NotebookBottomNav(
            currentIndex: 0,
            backgroundColor: Colors.white,
            onTap: (index) {
              switch (index) {
                case 0:
                  // Home
                  context.go(AppRoutes.home);
                  break;
                case 1:
                  // Add -> Add Expense sayfasına yönlendir
                  context.go(AppRoutes.addExpense);
                  break;
                case 2:
                  // Budget
                  context.go(AppRoutes.budget);
                  break;
                case 3:
                  // Analytics
                  context.go(AppRoutes.analytics);
                  break;
                case 4:
                  // Profile - giriş durumuna göre yönlendir
                  if (isLoggedIn) {
                    context.go(AppRoutes.profile);
                  } else {
                    context.go(AppRoutes.login);
                  }
                  break;
              }
            },
            items: const [
          NotebookBottomNavItem(
            icon: LucideIcons.house,
            activeIcon: LucideIcons.house,
            label: 'Home',
          ),
          NotebookBottomNavItem(
            icon: LucideIcons.circlePlus,
            activeIcon: LucideIcons.circlePlus,
            label: 'Add',
          ),
          NotebookBottomNavItem(
            icon: LucideIcons.wallet,
            activeIcon: LucideIcons.wallet,
            label: 'Budget',
          ),
          NotebookBottomNavItem(
            icon: LucideIcons.chartNoAxesColumnIncreasing,
            activeIcon: LucideIcons.chartNoAxesColumnIncreasing,
            label: 'Analytics',
          ),
          NotebookBottomNavItem(
            icon: LucideIcons.user,
            activeIcon: LucideIcons.user,
            label: 'Profile',
          ),
            ],
          );
        },
      ),
    );
  }

  // Quick Balance panel (üstteki büyük kart)
  Widget _buildQuickBalanceCard() {
    return NotebookCard(
      borderColor: const Color(0xFF4B4439),
      borderWidth: 2,
      borderBottomExtraWidth: 1.5,
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Row(
                children: [
                  Icon(LucideIcons.piggyBank, color: AppColors.foreground, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'Toplam Harcama',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.foreground,
                    ),
                  ),
                ],
              ),
              Text(
                'Budgets',
                style: TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF837C72),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Consumer(
                  builder: (context, ref, _) {
                    final expensesAsync = ref.watch(allExpensesProvider);
                    return expensesAsync.when(
                      loading: () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            '--',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF5F594E),
                            ),
                          ),
                        ],
                      ),
                      error: (_, __) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            '--',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF5F594E),
                            ),
                          ),
                        ],
                      ),
                      data: (expenses) {
                        final totalAmount = expenses.fold<double>(0.0, (sum, e) => sum + e.amount);
                        final now = DateTime.now();
                        final todayCount = expenses.where((e) =>
                          e.date.year == now.year && e.date.month == now.month && e.date.day == now.day
                        ).length;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '\$${totalAmount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF5F594E),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAD7BF),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                'Bugün • ${todayCount.toString()} işlem',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF5F594E),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Consumer(
                              builder: (context, ref, _) {
                                final expensesAsync = ref.watch(allExpensesProvider);
                                return expensesAsync.when(
                                  loading: () => const SizedBox.shrink(),
                                  error: (_, __) => const SizedBox.shrink(),
                                  data: (expenses) {
                                    final now = DateTime.now();
                                    final thisWeekStart = now.subtract(Duration(days: now.weekday - 1));
                                    final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));
                                    final lastWeekEnd = thisWeekStart.subtract(const Duration(days: 1));
                                    
                                    // Bu hafta ve geçen hafta harcamalarını hesapla
                                    final thisWeekExpenses = expenses.where((e) {
                                      final expenseDate = DateTime(e.date.year, e.date.month, e.date.day);
                                      return expenseDate.isAfter(thisWeekStart.subtract(const Duration(days: 1))) &&
                                             expenseDate.isBefore(now.add(const Duration(days: 1)));
                                    }).toList();
                                    
                                    final lastWeekExpenses = expenses.where((e) {
                                      final expenseDate = DateTime(e.date.year, e.date.month, e.date.day);
                                      return expenseDate.isAfter(lastWeekStart.subtract(const Duration(days: 1))) &&
                                             expenseDate.isBefore(lastWeekEnd.add(const Duration(days: 1)));
                                    }).toList();
                                    
                                    // Geçen hafta verisi yoksa trend kısmını gösterme
                                    if (lastWeekExpenses.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    
                                    final thisWeekTotal = thisWeekExpenses.fold<double>(0.0, (sum, e) => sum + e.amount);
                                    final lastWeekTotal = lastWeekExpenses.fold<double>(0.0, (sum, e) => sum + e.amount);
                                    
                                    if (lastWeekTotal == 0) {
                                      return const SizedBox.shrink();
                                    }
                                    
                                    final percentageChange = ((thisWeekTotal - lastWeekTotal) / lastWeekTotal) * 100;
                                    final isSavings = percentageChange <= 0; // Daha az harcadıysak tasarruf (yeşil)
                                    
                                    return Row(
                                      children: [
                                        Icon(
                                          isSavings ? Icons.trending_down : Icons.trending_up,
                                          size: 14,
                                          color: isSavings ? const Color(0xFF93C47D) : const Color(0xFFE74C3C),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Geçen haftaya göre ${percentageChange >= 0 ? '+' : ''}${percentageChange.toStringAsFixed(0)}%',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isSavings ? const Color(0xFF93C47D) : const Color(0xFFE74C3C),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Consumer(
                  builder: (context, ref, _) {
                    final expensesAsync = ref.watch(allExpensesProvider);
                    return expensesAsync.when(
                      loading: () => Column(
                        children: [
                          _miniHBar(label: '--', value: 0.0, color: AppColors.border),
                          const SizedBox(height: 8),
                          _miniHBar(label: '--', value: 0.0, color: AppColors.border),
                          const SizedBox(height: 8),
                          _miniHBar(label: '--', value: 0.0, color: AppColors.border),
                        ],
                      ),
                      error: (_, __) => Column(
                        children: [
                          _miniHBar(label: '--', value: 0.0, color: AppColors.border),
                          const SizedBox(height: 8),
                          _miniHBar(label: '--', value: 0.0, color: AppColors.border),
                          const SizedBox(height: 8),
                          _miniHBar(label: '--', value: 0.0, color: AppColors.border),
                        ],
                      ),
                      data: (expenses) {
                        if (expenses.isEmpty) {
                          return Column(
                            children: [
                              _miniHBar(label: 'Veri yok', value: 0.0, color: AppColors.border),
                              const SizedBox(height: 8),
                              _miniHBar(label: 'Veri yok', value: 0.0, color: AppColors.border),
                              const SizedBox(height: 8),
                              _miniHBar(label: 'Veri yok', value: 0.0, color: AppColors.border),
                            ],
                          );
                        }

                        // Kategorilere göre toplam harcama hesapla
                        final categoryTotals = <String, double>{};
                        for (final expense in expenses) {
                          categoryTotals[expense.categoryId] = 
                              (categoryTotals[expense.categoryId] ?? 0.0) + expense.amount;
                        }

                        // En yüksek 3 kategoriyi al
                        final sortedCategories = categoryTotals.entries.toList()
                          ..sort((a, b) => b.value.compareTo(a.value));
                        
                        final topCategories = sortedCategories.take(3).toList();
                        final totalAmount = categoryTotals.values.fold(0.0, (sum, amount) => sum + amount);

                        // Kategori isimlerini Türkçe'ye çevir
                        String getCategoryName(String categoryId) {
                          switch (categoryId.toLowerCase()) {
                            case 'food':
                            case 'food_dining':
                              return 'Food';
                            case 'transport':
                            case 'transportation':
                              return 'Transport';
                            case 'shopping':
                              return 'Shopping';
                            case 'entertainment':
                              return 'Entertainment';
                            case 'health':
                            case 'healthcare':
                              return 'Health';
                            case 'bills':
                            case 'utilities':
                              return 'Bills';
                            default:
                              return categoryId;
                          }
                        }

                        // Kategori renklerini kullan

                        return Column(
                          children: [
                            for (int i = 0; i < 3; i++) ...[
                              if (i < topCategories.length) ...[
                                _miniHBar(
                                  label: getCategoryName(topCategories[i].key),
                                  value: totalAmount > 0 ? topCategories[i].value / totalAmount : 0.0,
                                  color: CategoryIcons.getColor(topCategories[i].key),
                                ),
                              ] else ...[
                                _miniHBar(
                                  label: '--',
                                  value: 0.0,
                                  color: AppColors.border,
                                ),
                              ],
                              if (i < 2) const SizedBox(height: 8),
                            ],
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Latest Expenses listesi
  Widget _buildLatestExpensesList(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(LucideIcons.list, size: 16, color: Color(0xFF6B6358)),
                  SizedBox(width: 8),
                  Text(
                    'Latest Expenses',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B6358),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => _navigateToSpendingView(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border(
                      top: BorderSide(
                        color: const Color(0xFF4B4439),
                        width: 1,
                      ),
                      left: BorderSide(
                        color: const Color(0xFF4B4439),
                        width: 1,
                      ),
                      right: BorderSide(
                        color: const Color(0xFF4B4439),
                        width: 1,
                      ),
                      bottom: BorderSide(
                        color: const Color(0xFF4B4439),
                        width: 3, // Extra kalınlık sadece alttan
                      ),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4B4439),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 10,
                        color: Color(0xFF4B4439),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.paddingMD),
        if (user == null || (user.uid).isEmpty) ...[
          _expenseTile(
            context,
            title: 'Giriş gerekli',
            subtitle: 'Harcamaları görmek için giriş yapın',
            amount: '--',
            icon: Icons.lock_outline,
          ),
        ] else ...[
          Consumer(
            builder: (context, ref, _) {
              final asyncExpenses = ref.watch(
                expensesStreamProvider((userId: user.uid, limit: 10)),
              );
              return asyncExpenses.when(
                loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                error: (e, __) => _expenseTile(
                  context,
                  title: 'Yüklenemedi',
                  subtitle: 'Bağlantı hatası',
                  amount: '--',
                  icon: Icons.error_outline,
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return _expenseTile(
                      context,
                      title: 'Kayıt yok',
                      subtitle: 'Henüz harcama eklenmedi',
                      amount: '--',
                      icon: Icons.inbox_outlined,
                    );
                  }
                  return Column(
                    children: [
                      for (final exp in items.take(3)) ...[
                        _expenseTile(
                          context,
                          title: exp.title,
                          subtitle: _formatSubtitle(exp.date, exp.categoryId),
                          amount: _formatAmount(exp.amount, exp.currency),
                          categoryId: exp.categoryId,
                          expenseId: exp.id.isNotEmpty ? exp.id : null,
                        ),
                        const SizedBox(height: AppDimensions.paddingXS),
                      ],
                    ],
                  );
                },
              );
            },
          ),
        ],
      ],
    );
  }

  String _formatAmount(double amount, String currency) {
    final prefix = currency == 'USD' || currency == '24' ? '24' : '';
    return '\$${amount.toStringAsFixed(2)}';
  }

  String _formatSubtitle(DateTime date, String categoryId) {
    final now = DateTime.now();
    final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
    final isYesterday = date.difference(DateTime(now.year, now.month, now.day)).inDays == -1;
    final dayText = isToday
        ? 'Today'
        : (isYesterday ? 'Yesterday' : _weekdayShort(date.weekday));
    return '$dayText • $categoryId';
  }

  String _weekdayShort(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }

  Widget _expenseTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String amount,
    IconData? icon,
    String? categoryId,
    String? expenseId,
  }) {
    // Kategori varsa kategori icon'unu kullan, yoksa varsayılan icon'u kullan
    final displayIcon = categoryId != null 
        ? CategoryIcons.getIcon(categoryId)
        : (icon ?? Icons.receipt_long);
    final displayColor = const Color(0xFF4B4439); // Notebook teması koyu gri

    return NotebookCard(
      borderColor: const Color(0xFF4B4439),
      borderWidth: 2,
      borderBottomExtraWidth: 1,
      backgroundColor: Colors.white,
      borderRadius: 16,
      onTap: expenseId != null ? () => _navigateToExpenseDetails(context, expenseId) : null,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEAD7BF), // "This month" kutusuyla aynı renk
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: displayColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              displayIcon, 
              size: 20, 
              color: displayColor,
            ),
          ),
          const SizedBox(width: AppDimensions.paddingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2B2220),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF5F594E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF2B2220),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToExpenseDetails(BuildContext context, String expenseId) {
    final uri = Uri(path: AppRoutes.expenseDetail, queryParameters: {'id': expenseId});
    context.push(uri.toString());
  }

  void _navigateToSpendingView(BuildContext context) {
    context.push(AppRoutes.spendingView);
  }

  // Overview paneli (grafik placeholder)
  Widget _buildOverviewPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotebookCard(
          borderColor: const Color(0xFF4B4439),
          borderWidth: 2,
          backgroundColor: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.assessment_outlined, size: 13, color: AppColors.foreground),
                  SizedBox(width: 6),
                  Text(
                    'Overview',
                    style: TextStyle(
                      fontSize: 11.6,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7C756B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DashedBorderContainer(
                borderColor: const Color(0xFF4B4439),
                strokeWidth: 1.5,
                borderRadius: 6,
                dashLength: 6,
                gapLength: 4,
                padding: const EdgeInsets.all(12),
                child: const SizedBox(
                  height: 136,
                  child: Center(
                    child: Text(
                      'Sketch bar + pie chart preview',
                      style: TextStyle(
                        fontSize: 12.0,
                        color: Color(0xFF5F594E),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Alt iki aksiyon butonu: Add Expense & Plan Budget
  Widget _buildActionButtonsRow(BuildContext context) {
    return NotebookCard(
      borderColor: const Color(0xFF4B4439),
      borderWidth: 2,
      borderBottomExtraWidth: 1.5,
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_fix_high, size: 16, color: Color(0xFF706A5F)),
                  SizedBox(width: 8),
                  Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4B4439),
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(LucideIcons.settings2, size: 16, color: Color(0xFF4B4439)),
                label: const Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B4439),
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF4B4439),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Color(0xFF2B2220), width: 1.5),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: AppDimensions.paddingMD),
          SizedBox(
            height: 82,
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.go(AppRoutes.addExpense),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: const Border(
                          top: BorderSide(color: Color(0xFF4B4439), width: 2),
                          left: BorderSide(color: Color(0xFF4B4439), width: 2),
                          right: BorderSide(color: Color(0xFF4B4439), width: 2),
                          bottom: BorderSide(color: Color(0xFF4B4439), width: 3),
                        ),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_circle_outline, size: 18, color: Color(0xFF4B4439)),
                            SizedBox(height: 6),
                            Text(
                              'Add Expense',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4B4439),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingSM),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push(AppRoutes.addBudget),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: const Border(
                          top: BorderSide(color: Color(0xFF4B4439), width: 2),
                          left: BorderSide(color: Color(0xFF4B4439), width: 2),
                          right: BorderSide(color: Color(0xFF4B4439), width: 2),
                          bottom: BorderSide(color: Color(0xFF4B4439), width: 3),
                        ),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.account_balance_wallet_outlined, size: 18, color: Color(0xFF4B4439)),
                            SizedBox(height: 6),
                            Text(
                              'Plan Budget',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4B4439),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingSM),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push(AppRoutes.budget),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: const Border(
                          top: BorderSide(color: Color(0xFF4B4439), width: 2),
                          left: BorderSide(color: Color(0xFF4B4439), width: 2),
                          right: BorderSide(color: Color(0xFF4B4439), width: 2),
                          bottom: BorderSide(color: Color(0xFF4B4439), width: 3),
                        ),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.emoji_events_outlined, size: 18, color: Color(0xFF4B4439)),
                            SizedBox(height: 6),
                            Text(
                              'Set Goal',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4B4439),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingSM),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {},
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: const Border(
                          top: BorderSide(color: Color(0xFF4B4439), width: 2),
                          left: BorderSide(color: Color(0xFF4B4439), width: 2),
                          right: BorderSide(color: Color(0xFF4B4439), width: 2),
                          bottom: BorderSide(color: Color(0xFF4B4439), width: 3),
                        ),
                      ),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.autorenew, size: 18, color: Color(0xFF4B4439)),
                            SizedBox(height: 6),
                            Text(
                              'Recurring',
                              style: TextStyle(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4B4439),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Financial Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingMD),
        Row(
          children: [
            Expanded(
              child: NotebookCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Month-to-Date Spend',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingSM),
                    const Text(
                      '\$1,035',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingXS),
                    Text(
                      'Across all categories',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.foreground.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppDimensions.paddingMD),
            Expanded(
              child: NotebookCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Budgets Tracked',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingSM),
                    const Text(
                      '6',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.paddingXS),
                    Text(
                      '3 close to limit',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.foreground.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.foreground,
              ),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(
                Icons.add,
                size: 16,
                color: AppColors.primary,
              ),
              label: const Text(
                'Add',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingMD),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionButton(
                icon: Icons.wallet_outlined,
                label: 'Add Expense',
                onTap: () {},
              ),
            ),
            const SizedBox(width: AppDimensions.paddingMD),
            Expanded(
              child: _buildQuickActionButton(
                icon: Icons.flag_outlined,
                label: 'Set Goal',
                onTap: () {},
              ),
            ),
            const SizedBox(width: AppDimensions.paddingMD),
            Expanded(
              child: _buildQuickActionButton(
                icon: Icons.send_outlined,
                label: 'Transfer',
                onTap: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: NotebookCard(
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppDimensions.paddingSM),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.foreground,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendingCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Spending Categories',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.foreground,
              ),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(
                Icons.edit_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              label: const Text(
                'Edit',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingMD),
        Column(
          children: [
            _buildCategoryCard(
              icon: Icons.restaurant_outlined,
              category: 'Food & Dining',
              amount: '\$320',
              progress: 0.6,
              color: AppColors.warning,
            ),
            const SizedBox(height: AppDimensions.paddingMD),
            _buildCategoryCard(
              icon: Icons.shopping_bag_outlined,
              category: 'Shopping',
              amount: '\$210',
              progress: 0.4,
              color: AppColors.warning,
            ),
            const SizedBox(height: AppDimensions.paddingMD),
            _buildCategoryCard(
              icon: Icons.directions_bus_outlined,
              category: 'Transport',
              amount: '\$95',
              progress: 0.3,
              color: AppColors.warning,
            ),
            const SizedBox(height: AppDimensions.paddingMD),
            _buildCategoryCard(
              icon: Icons.celebration_outlined,
              category: 'Entertainment',
              amount: '\$410',
              progress: 0.9,
              color: AppColors.destructive,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryCard({
    required IconData icon,
    required String category,
    required String amount,
    required double progress,
    required Color color,
  }) {
    return NotebookCard(
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 24,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppDimensions.paddingMD),
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
              ),
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.paddingMD),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsights() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Insights',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.foreground,
              ),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: const Icon(
                Icons.note_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              label: const Text(
                'Notes',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingMD),
        NotebookCard(
          borderColor: const Color(0xFF4B4439),
          borderWidth: 2,
          backgroundColor: const Color(0xFFFEF9F2),
          child: Column(
            children: [
              const Text(
                'Spending Breakdown',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingMD),
              // Placeholder for donut chart
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.border,
                    width: 2,
                  ),
                ),
                child: const Center(
                  child: Text(
                    'Chart\nComing Soon',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.foreground,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.paddingMD),
              const Text(
                'Food ↑',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingSM),
              TextButton(
                onPressed: () {},
                child: const Text(
                  'Save more →',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniHBar({required String label, required double value, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF5F594E),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${(value * 100).round()}%',
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF5F594E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Container(
          height: 9,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Color(0xFF4B4439), width: 1.5),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: constraints.maxWidth * value,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklySpend() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Weekly Spend',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingMD),
        NotebookCard(
          child: Column(
            children: [
              const Text(
                'This Week',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingMD),
              // Placeholder for bar chart
              Container(
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.border.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(AppDimensions.smallRadius),
                ),
                child: const Center(
                  child: Text(
                    'Bar Chart\nComing Soon',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.foreground,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Basit dashed border container - top-level
class DashedBorderContainer extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final double strokeWidth;
  final double borderRadius;
  final double dashLength;
  final double gapLength;
  final EdgeInsetsGeometry? padding;

  const DashedBorderContainer({
    super.key,
    required this.child,
    this.borderColor = const Color(0xFF4B4439),
    this.strokeWidth = 1.5,
    this.borderRadius = 6,
    this.dashLength = 6,
    this.gapLength = 4,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(
        color: borderColor,
        strokeWidth: strokeWidth,
        radius: borderRadius,
        dashLength: dashLength,
        gapLength: gapLength,
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(8.0),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashLength;
  final double gapLength;

  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.dashLength,
    required this.gapLength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final path = Path()..addRRect(rect);
    final metrics = path.computeMetrics().toList();
    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final extract = metric.extractPath(distance, distance + dashLength);
        canvas.drawPath(extract, paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RuledPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgLinePaint = Paint()
      ..color = const Color(0xFFE6DACC).withOpacity(0.6)
      ..strokeWidth = 1.0;

    // Horizontal lines every 24 px, start a bit below app bar perforation
    const spacing = 24.0;
    for (double y = 8; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bgLinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

