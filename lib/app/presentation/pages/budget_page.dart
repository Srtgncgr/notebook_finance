import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/category_icons.dart';
import '../providers/expense_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/budget_provider.dart';
import '../providers/category_budget_provider.dart';
import '../providers/usecase_providers.dart';
import '../../domain/entities/monthly_budget.dart';
import '../../domain/entities/category_budget.dart';
import '../widgets/notebook_app_bar.dart';
import '../widgets/notebook_card.dart';
import '../widgets/notebook_bottom_nav.dart';

class BudgetPage extends ConsumerStatefulWidget {
  const BudgetPage({super.key});

  @override
  ConsumerState<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends ConsumerState<BudgetPage> {
  void _onEditBudget(dynamic budget) async {
    if (budget == null) return;
    // Basit bir bottom sheet ile sadece tutarı hızlı düzenleyelim; istenirse genişletiriz
    final controller = TextEditingController(text: budget.budgetAmount.toStringAsFixed(0));
    final newAmount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: Color(0xFF4B4439), width: 2),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16, right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Bütçeyi Düzenle',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF4B4439)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tutar',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4B4439),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    final v = double.tryParse(controller.text.trim());
                    if (v != null && v > 0) {
                      Navigator.of(context).pop(v);
                    }
                  },
                  child: const Text('Kaydet'),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (newAmount != null) {
      try {
        final usecase = ref.read(updateCategoryBudgetUseCaseProvider);
        await usecase(budget.copyWith(budgetAmount: newAmount));
        ref.invalidate(currentMonthCategoryBudgetsProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bütçe güncellendi')), 
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: $e')),
          );
        }
      }
    }
  }

  Widget _buildOverviewItem(dynamic budget, double spent) {
    final categoryId = budget.categoryId as String;
    final budgetAmount = (budget.budgetAmount as num).toDouble();
    final subtitleParts = <String>[];
    // amount + cycle
    subtitleParts.add('\$${budgetAmount.toStringAsFixed(0)} ${budget.resetCycle}');
    if ((budget.alertThresholdPercent as int?) != null) {
      subtitleParts.add('${budget.alertThresholdPercent}% alert');
    }
    final subtitle = subtitleParts.join(' • ');
    final progress = budgetAmount > 0 ? (spent / budgetAmount).clamp(0.0, 1.0) : 0.0;

    return InkWell(
      onTap: () {
        context.push(AppRoutes.budgetPlanning, extra: budget);
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF4B4439), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon capsule
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAD7BF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF4B4439), width: 1),
                ),
                child: Center(child: CategoryIcons.buildIconWidget(categoryId, size: 18)),
              ),
              const SizedBox(width: 10),
              // Title + subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (budget.customCategoryName as String?)?.isNotEmpty == true
                          ? (budget.customCategoryName as String)
                          : CategoryIcons.getName(categoryId),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4B4439),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF5F594E),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Amounts
              Text(
                '\$${spent.toStringAsFixed(0)} / ',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B4439),
                ),
              ),
              Text(
                '\$${budgetAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B4439),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar (fixed amber fill, brown border)
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF4B4439), width: 1.5),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2C94C), // amber
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              },
            ),
          ),
          ],
        ),
      ),
    );
  }
  void _onDeleteBudget(dynamic budget) async {
    if (budget == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF4B4439), width: 2),
        ),
        title: const Text('Bütçeyi sil'),
        content: const Text('Bu bütçeyi silmek istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final usecase = ref.read(deleteCategoryBudgetUseCaseProvider);
        await usecase(budget.id as String);
        ref.invalidate(currentMonthCategoryBudgetsProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bütçe silindi')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: $e')),
          );
        }
      }
    }
  }
  String _selectedPeriod = 'this_month';
  DateTime _selectedDate = DateTime.now();
  bool _isExpanded = false; // Budget Overview genişletme durumu

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: NotebookAppBar(
        title: 'Bütçe',
        titleIcon: Icons.account_balance_wallet_outlined,
        actions: [
          IconButton(
            onPressed: () => _showPeriodSelector(context),
            icon: const Icon(Icons.calendar_month, color: AppColors.foreground),
          ),
          IconButton(
            onPressed: () => context.push(AppRoutes.addBudget),
            icon: const Icon(Icons.add, color: AppColors.foreground),
          ),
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
            // Ruled paper background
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
                   _buildBudgetSummary(),
                   const SizedBox(height: AppDimensions.paddingMD),
                   _buildQuickActions(),
                   const SizedBox(height: AppDimensions.paddingMD),
                   _buildBudgetOverview(),
                   const SizedBox(height: AppDimensions.paddingMD),
                   _buildInsightsCard(),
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
            currentIndex: 2, // Budget sayfası index'i
            backgroundColor: Colors.white,
            onTap: (index) {
              switch (index) {
                case 0:
                  // Home
                  context.go(AppRoutes.home);
                  break;
                case 1:
                  // Add (ileride add expense sayfasına)
                  // context.go(AppRoutes.addExpense);
                  break;
                case 2:
                  // Budget - zaten bu sayfadayız
                  break;
                case 3:
                  // Analytics
                  // context.go(AppRoutes.analytics);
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


  @override
  void dispose() {
    super.dispose();
  }


  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _deleteBudget(String budgetId) async {
    try {
      final deleteBudgetUseCase = ref.read(deleteMonthlyBudgetUseCaseProvider);
      await deleteBudgetUseCase(budgetId);
      
      _showSuccessSnackBar('Bütçe silindi');
      
      // Refresh budget data
      ref.invalidate(monthlyBudgetProvider);
      ref.invalidate(currentMonthBudgetsProvider);
      
    } catch (e) {
      _showErrorSnackBar('Hata: ${e.toString()}');
    }
  }

  Future<void> _updateBudget(String budgetId, double newAmount) async {
    try {
      final updateBudgetUseCase = ref.read(updateMonthlyBudgetUseCaseProvider);
      await updateBudgetUseCase(
        id: budgetId,
        totalBudget: newAmount,
        currency: 'USD',
      );
      
      _showSuccessSnackBar('Bütçe güncellendi');
      
      // Refresh budget data
      ref.invalidate(monthlyBudgetProvider);
      ref.invalidate(currentMonthBudgetsProvider);
      
    } catch (e) {
      _showErrorSnackBar('Hata: ${e.toString()}');
    }
  }

  Widget _buildBudgetList() {
    return Consumer(
      builder: (context, ref, _) {
        final budgetsAsync = ref.watch(currentMonthBudgetsProvider);
        
        return budgetsAsync.when(
          loading: () => NotebookCard(
            borderColor: const Color(0xFF4B4439),
            borderWidth: 2,
            backgroundColor: Colors.white,
            child: const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingMD),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (error, stack) => NotebookCard(
            borderColor: const Color(0xFF4B4439),
            borderWidth: 2,
            backgroundColor: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMD),
              child: Center(
                child: Column(
                  children: [
                    const Text(
                      'Bütçe verileri yüklenemedi',
                      style: TextStyle(color: Color(0xFF5F594E)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Hata: $error',
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          data: (budgets) {
            if (budgets.isEmpty) {
              return const SizedBox.shrink(); // Boşsa gizle
            }
            
            return NotebookCard(
              borderColor: const Color(0xFF4B4439),
              borderWidth: 2,
              backgroundColor: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Başlık
                    const Text(
                      'Mevcut Bütçeler',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF4B4439),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Bütçe listesi
                    ...budgets.map((budget) => _buildBudgetItem(budget)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBudgetItem(MonthlyBudget budget) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFFFAF9F7),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aralık ${budget.year}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B4439),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${budget.totalBudget.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF4B4439),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              // Düzenle butonu
              GestureDetector(
                onTap: () => _showEditBudgetDialog(budget),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 16,
                    color: Color(0xFF4B4439),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Sil butonu
              GestureDetector(
                onTap: () => _showDeleteBudgetDialog(budget),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.delete,
                    size: 16,
                    color: Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditBudgetDialog(MonthlyBudget budget) {
    final controller = TextEditingController(text: budget.totalBudget.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bütçe Düzenle'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Miktar',
            prefixText: '\$',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              final newAmount = double.tryParse(controller.text);
              if (newAmount != null && newAmount > 0) {
                _updateBudget(budget.id, newAmount);
                Navigator.pop(context);
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _showDeleteBudgetDialog(MonthlyBudget budget) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bütçe Sil'),
        content: Text('Bu bütçeyi silmek istediğinizden emin misiniz?\n\n\$${budget.totalBudget.toStringAsFixed(0)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              _deleteBudget(budget.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return NotebookCard(
      borderColor: const Color(0xFF4B4439),
      borderWidth: 2,
      borderBottomExtraWidth: 1.5,
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: AppDimensions.paddingMD),
          SizedBox(
            height: 82,
            child: Row(
              children: [
                // 1. Bütçe Planla
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push(AppRoutes.budgetPlanning),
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
                            Icon(Icons.calculate_outlined, size: 18, color: Color(0xFF4B4439)),
                            SizedBox(height: 6),
                            Text(
                              'Bütçe Planla',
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
                // 2. Hedefler
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push(AppRoutes.goals),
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
                              'Hedefler',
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
                // 3. Tekrarlanan Harcamalar
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push(AppRoutes.recurringExpenses),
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
                              'Tekrarlanan',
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
                // 4. Raporlar
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => context.push(AppRoutes.reports),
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
                            Icon(Icons.analytics, size: 18, color: Color(0xFF4B4439)),
                            SizedBox(height: 6),
                            Text(
                              'Raporlar',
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

  Widget _buildBudgetSummary() {
    return Consumer(
      builder: (context, ref, _) {
        final expensesAsync = ref.watch(allExpensesProvider);
        final categoryBudgetsAsync = ref.watch(currentMonthCategoryBudgetsProvider);
        
        return expensesAsync.when(
          loading: () => _buildBudgetSummaryCard(
            plannedAmount: 0.0,
            spentAmount: 0.0,
            remainingAmount: 0.0,
            isLoading: true,
          ),
          error: (_, __) => _buildBudgetSummaryCard(
            plannedAmount: 0.0,
            spentAmount: 0.0,
            remainingAmount: 0.0,
            isLoading: false,
            hasError: true,
          ),
          data: (expenses) {
            // Bu ayın harcamalarını hesapla
            final now = DateTime.now();
            final monthStart = DateTime(now.year, now.month, 1);
            final monthEnd = DateTime(now.year, now.month + 1, 0);
            
            final monthlyExpenses = expenses.where((e) {
              final expenseDate = DateTime(e.date.year, e.date.month, e.date.day);
              return expenseDate.isAfter(monthStart.subtract(const Duration(days: 1))) &&
                     expenseDate.isBefore(monthEnd.add(const Duration(days: 1)));
            }).toList();
            
            final spentAmount = monthlyExpenses.fold<double>(0.0, (sum, e) => sum + e.amount);
            
            // Kategori budget'larını topla
            final categoryBudgets = categoryBudgetsAsync.valueOrNull ?? [];
            final plannedAmount = categoryBudgets.fold<double>(0.0, (sum, budget) => sum + budget.budgetAmount);
            final remainingAmount = plannedAmount - spentAmount;
            
            return _buildBudgetSummaryCard(
              plannedAmount: plannedAmount,
              spentAmount: spentAmount,
              remainingAmount: remainingAmount,
              isLoading: false,
            );
          },
        );
      },
    );
  }

  Widget _buildBudgetSummaryCard({
    required double plannedAmount,
    required double spentAmount,
    required double remainingAmount,
    bool isLoading = false,
    bool hasError = false,
  }) {
    if (hasError) {
      return NotebookCard(
        borderColor: const Color(0xFF4B4439),
        borderWidth: 2,
        borderBottomExtraWidth: 1.5,
        backgroundColor: Colors.white,
        child: const Padding(
          padding: EdgeInsets.all(AppDimensions.paddingMD),
          child: Center(
            child: Text(
              'Bütçe verileri yüklenemedi',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF5F594E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    if (isLoading) {
      return NotebookCard(
        borderColor: const Color(0xFF4B4439),
        borderWidth: 2,
        borderBottomExtraWidth: 1.5,
        backgroundColor: Colors.white,
        child: const Padding(
          padding: EdgeInsets.all(AppDimensions.paddingMD),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      );
    }

    final progress = plannedAmount > 0 ? (spentAmount / plannedAmount).clamp(0.0, 1.0) : 0.0;
    final now = DateTime.now();
    final monthNames = [
      '', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    final currentMonth = '${monthNames[now.month]} ${now.year}';
    
    return NotebookCard(
      borderColor: const Color(0xFF4B4439),
      borderWidth: 2,
      borderBottomExtraWidth: 1.5,
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık + Ay
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Monthly Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.foreground,
                ),
              ),
              Row(
                children: [
                  Text(
                    currentMonth,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAD7BF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.edit,
                      size: 12,
                      color: const Color(0xFF5F594E),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 3 metrik yan yana
          Row(
            children: [
              // Planned
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Planned',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${plannedAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              ),
              // Spent
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spent',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${spentAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              ),
              // Remaining
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Remaining',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF9CA3AF),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${remainingAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar başlığı ve yüzde
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress',
                style: TextStyle(
                  fontSize: 11.5,
                  color: const Color(0xFF5F594E),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  fontSize: 11.5,
                  color: const Color(0xFF5F594E),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          // Progress bar - ana sayfa stili
          Container(
            height: 9,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF4B4439), width: 1.5),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      color: AppColors.warning, // Ana sayfadaki sarı renk
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return NotebookCard(
      borderColor: const Color(0xFF4B4439),
      borderWidth: 2,
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.calendar_month, color: AppColors.foreground, size: 16),
                SizedBox(width: 8),
                Text(
                  'Zaman Dilimi',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildPeriodChip('Bu Ay', 'this_month', _selectedPeriod == 'this_month'),
                const SizedBox(width: 8),
                _buildPeriodChip('Geçen Ay', 'last_month', _selectedPeriod == 'last_month'),
                const SizedBox(width: 8),
                _buildPeriodChip('Özel', 'custom', _selectedPeriod == 'custom'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodChip(String label, String value, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEAD7BF) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF4B4439) : const Color(0xFF4B4439).withOpacity(0.4),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF4B4439),
          ),
        ),
      ),
    );
  }



  Widget _buildBudgetOverview() {
    return Consumer(
      builder: (context, ref, _) {
        final expensesAsync = ref.watch(allExpensesProvider);
        final categoryBudgetsAsync = ref.watch(currentMonthCategoryBudgetsProvider);

        return expensesAsync.when(
          loading: () => NotebookCard(
            borderColor: const Color(0xFF4B4439),
            borderWidth: 2,
            backgroundColor: Colors.white,
            child: const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingMD),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ),
          error: (error, stack) => NotebookCard(
            borderColor: const Color(0xFF4B4439),
            borderWidth: 2,
            backgroundColor: Colors.white,
            child: const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingMD),
              child: Center(child: Text('Budget verileri yüklenemedi', style: TextStyle(color: Color(0xFF5F594E)))),
            ),
          ),
          data: (expenses) {
            final budgets = categoryBudgetsAsync.valueOrNull ?? [];
            if (budgets.isEmpty) return const SizedBox.shrink();

            final totals = <String, double>{};
            for (final e in expenses) {
              totals[e.categoryId] = (totals[e.categoryId] ?? 0) + e.amount;
            }

            return NotebookCard(
              borderColor: const Color(0xFF4B4439),
              borderWidth: 2,
              backgroundColor: Colors.white,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Budget Overview',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF4B4439)),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      children: budgets.map((b) {
                        final spent = totals[b.categoryId] ?? 0.0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildOverviewItem(b, spent),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Kompakt 2x2 Grid
  Widget _buildCompactGrid(List<String> topCategories, Map<String, double> budgetMap, Map<String, double> categoryTotals, Map<String, dynamic> budgetByCategory) {
    return GridView.builder(
      key: const ValueKey('compact_grid'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: topCategories.length,
      itemBuilder: (context, index) {
        final categoryId = topCategories[index];
        final budgetAmount = budgetMap[categoryId] ?? 0.0;
        final spentAmount = categoryTotals[categoryId] ?? 0.0;
        
        return _buildCategoryOverviewCard(
          categoryId: categoryId,
          spentAmount: spentAmount,
          budgetAmount: budgetAmount,
          budget: budgetByCategory[categoryId],
        );
      },
    );
  }

  // Genişletilmiş Liste (Tüm kategoriler)
  Widget _buildExpandedCategoryList(Map<String, double> budgetMap, Map<String, double> categoryTotals, Map<String, dynamic> budgetByCategory) {
    final allCategories = CategoryIcons.getAllCategories(); // Tüm kategorileri al
    
    // Kategorileri sırala: önce budget'ı olanlar, sonra olmayanlar
    final sortedCategories = allCategories.toList()
      ..sort((a, b) {
        final aHasBudget = budgetMap.containsKey(a);
        final bHasBudget = budgetMap.containsKey(b);
        
        if (aHasBudget && !bHasBudget) return -1; // a önce gelsin
        if (!aHasBudget && bHasBudget) return 1;  // b önce gelsin
        return 0; // aynı durumda sıralama değişmesin
      });
    
    return Column(
      key: const ValueKey('expanded_list'),
      children: sortedCategories.map((categoryId) {
        final budgetAmount = budgetMap[categoryId] ?? 0.0;
        final spentAmount = categoryTotals[categoryId] ?? 0.0;
        
        // Budget'ı olmayan kategorileri de göster ama farklı stil ile
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildExpandedCategoryCard(
            categoryId: categoryId,
            spentAmount: spentAmount,
            budgetAmount: budgetAmount,
            hasBudget: budgetMap.containsKey(categoryId),
            budget: budgetByCategory[categoryId],
          ),
        );
      }).toList(),
    );
  }

  // Genişletilmiş kategori kartı (tek sıra)
  Widget _buildExpandedCategoryCard({
    required String categoryId,
    required double spentAmount,
    required double budgetAmount,
    bool hasBudget = true,
    dynamic budget,
  }) {
    final progressPercentage = budgetAmount > 0 ? (spentAmount / budgetAmount).clamp(0.0, 1.2) : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.2), width: 1),
        color: Colors.white,
      ),
      child: Row(
        children: [
          // İkon
          CategoryIcons.buildIconWidget(categoryId, size: 20),
          const SizedBox(width: 12),
          
          // Kategori adı
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        (budget?.customCategoryName as String?)?.isNotEmpty == true
                            ? (budget.customCategoryName as String)
                            : CategoryIcons.getName(categoryId),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4B4439),
                        ),
                      ),
                    ),
                    if ((budget?.alertThresholdPercent as int?) != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFF4B4439), width: 1),
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white,
                        ),
                        child: Text(
                          '${budget.alertThresholdPercent}%',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B4439),
                          ),
                        ),
                      ),
                  ],
                ),
                if ((budget?.notes as String?)?.isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      budget.notes as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: const Color(0xFF5F594E).withOpacity(0.8),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Progress bar veya budget yok mesajı
          Expanded(
            flex: 3,
            child: hasBudget 
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress bar
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF4B4439), width: 1.5),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: constraints.maxWidth * progressPercentage,
                              decoration: BoxDecoration(
                                color: CategoryIcons.getColor(categoryId),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Miktar bilgisi
                    Text(
                      '\$${spentAmount.toStringAsFixed(0)} / \$${budgetAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF5F594E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            side: const BorderSide(color: Color(0xFF4B4439), width: 1),
                            foregroundColor: const Color(0xFF4B4439),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _onEditBudget(budget),
                          child: const Text(
                            'Düzenle',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            side: const BorderSide(color: Color(0xFFB00020), width: 1),
                            foregroundColor: const Color(0xFFB00020),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _onDeleteBudget(budget),
                          child: const Text(
                            'Sil',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Budget yok mesajı
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAD7BF),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.3), width: 1),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Sadece harcama bilgisi
                    Text(
                      'Harcama: \$${spentAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF5F594E),
                      ),
                    ),
                    Text(
                      'Budget planlanmamış',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF5F594E).withOpacity(0.7),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryOverviewCard({
    required String categoryId,
    required double spentAmount,
    required double budgetAmount,
    dynamic budget,
  }) {
    final progressPercentage = budgetAmount > 0 ? (spentAmount / budgetAmount).clamp(0.0, 1.0) : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Üst kısım - İkon + isim
          Row(
            children: [
              CategoryIcons.buildIconWidget(categoryId, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        (budget?.customCategoryName as String?)?.isNotEmpty == true
                            ? (budget.customCategoryName as String)
                            : CategoryIcons.getName(categoryId),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4B4439),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if ((budget?.alertThresholdPercent as int?) != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFF4B4439), width: 1),
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white,
                        ),
                        child: Text(
                          '${budget.alertThresholdPercent}%',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4B4439),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Progress bar - Monthly Summary stili
          Container(
            height: 9,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF4B4439), width: 1.5),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: constraints.maxWidth * progressPercentage,
                    decoration: BoxDecoration(
                      color: CategoryIcons.getColor(categoryId), // Her zaman kategori rengi
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Alt kısım - Spent / Budget + not
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '\$${spentAmount.toStringAsFixed(0)} / \$${budgetAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B4439),
                ),
              ),
              if ((budget?.notes as String?)?.isNotEmpty == true)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    budget.notes as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: const Color(0xFF5F594E).withOpacity(0.8),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBudgets() {
    return Consumer(
      builder: (context, ref, _) {
        final expensesAsync = ref.watch(allExpensesProvider);
        final categoryBudgetsAsync = ref.watch(currentMonthCategoryBudgetsProvider);
        
        return expensesAsync.when(
          loading: () => NotebookCard(
            borderColor: const Color(0xFF4B4439),
            borderWidth: 2,
            backgroundColor: const Color(0xFFFDFBF7),
            child: const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingMD),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ),
          error: (_, __) => NotebookCard(
            borderColor: const Color(0xFF4B4439),
            borderWidth: 2,
            backgroundColor: const Color(0xFFFDFBF7),
            child: const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingMD),
              child: Center(
                child: Text(
                  'Kategori verileri yüklenemedi',
                  style: TextStyle(color: Color(0xFF5F594E)),
                ),
              ),
            ),
          ),
          data: (expenses) {
            // Kategori budget'larını al
            final categoryBudgets = categoryBudgetsAsync.valueOrNull ?? [];
            final budgetMap = <String, double>{};
            for (final budget in categoryBudgets) {
              budgetMap[budget.categoryId] = budget.budgetAmount;
            }
            
            // Kategorilere göre harcamaları grupla
            final categoryTotals = <String, double>{};
            for (final expense in expenses) {
              categoryTotals[expense.categoryId] = 
                  (categoryTotals[expense.categoryId] ?? 0.0) + expense.amount;
            }
            
            // En yüksek 4 kategoriyi al
            final sortedCategories = categoryTotals.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));
            
            final topCategories = sortedCategories.take(4).toList();
            
            return NotebookCard(
              borderColor: const Color(0xFF4B4439),
              borderWidth: 2,
              backgroundColor: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Başlık + Adjust butonu
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Categories',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4B4439),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            // Adjust butonu işlevi
                          },
                          child: const Text(
                            'Adjust >',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B4439),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Kategori listesi
                    if (topCategories.isEmpty)
                      const Center(
                        child: Text(
                          'Henüz harcama verisi yok',
                          style: TextStyle(
                            color: Color(0xFF5F594E),
                            fontSize: 14,
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (int i = 0; i < topCategories.length; i++) ...[
                            _buildCategoryItem(
                              categoryId: topCategories[i].key,
                              spentAmount: topCategories[i].value,
                              budgetAmount: budgetMap[topCategories[i].key] ?? 0.0, // Gerçek kategori budget'ı
                            ),
                            if (i < topCategories.length - 1) ...[
                              const SizedBox(height: 16),
                              _buildDashedDivider(),
                              const SizedBox(height: 16),
                            ],
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCategoryItem({
    required String categoryId,
    required double spentAmount,
    required double budgetAmount,
  }) {
    return Row(
      children: [
        // Sol taraf - İkon + isim + harcama
        CategoryIcons.buildIconWidget(categoryId, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                CategoryIcons.getName(categoryId),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B4439),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Planned \$${budgetAmount.toStringAsFixed(0)} • Spent \$${spentAmount.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF5F594E),
                ),
              ),
            ],
          ),
        ),
        // Sağ taraf - Kalan miktar
        Text(
          '\$${(budgetAmount - spentAmount).toStringAsFixed(0)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: (budgetAmount - spentAmount) >= 0 ? const Color(0xFF4B4439) : Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildDashedDivider() {
    return CustomPaint(
      painter: DashedBorderPainter(),
      child: Container(
        height: 1,
        width: double.infinity,
      ),
    );
  }

  Widget _buildInsightsCard() {
    return Consumer(
      builder: (context, ref, _) {
        final expensesAsync = ref.watch(allExpensesProvider);
        
        return expensesAsync.when(
          loading: () => NotebookCard(
            borderColor: const Color(0xFF4B4439),
            borderWidth: 2,
            backgroundColor: Colors.white,
            child: const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingMD),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ),
          error: (_, __) => NotebookCard(
            borderColor: const Color(0xFF4B4439),
            borderWidth: 2,
            backgroundColor: Colors.white,
            child: const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingMD),
              child: Center(
                child: Text(
                  'Insights verileri yüklenemedi',
                  style: TextStyle(color: Color(0xFF5F594E)),
                ),
              ),
            ),
          ),
          data: (expenses) {
            // Hesaplamalar
            final totalSpent = expenses.fold<double>(0.0, (sum, e) => sum + e.amount);
            const totalBudget = 5000.0; // Mock data
            final budgetUsedPercentage = (totalSpent / totalBudget * 100).round();
            
            // En çok harcama yapılan kategori
            final categoryTotals = <String, double>{};
            for (final expense in expenses) {
              categoryTotals[expense.categoryId] = 
                  (categoryTotals[expense.categoryId] ?? 0.0) + expense.amount;
            }
            
            final topCategory = categoryTotals.isNotEmpty 
                ? categoryTotals.entries.reduce((a, b) => a.value > b.value ? a : b)
                : null;
            
            // Günlük harcama hedefi (ayın kalan günleri için)
            final now = DateTime.now();
            final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
            final remainingDays = daysInMonth - now.day + 1;
            final remainingBudget = totalBudget - totalSpent;
            final dailyPace = remainingDays > 0 ? remainingBudget / remainingDays : 0.0;
            
            return NotebookCard(
              borderColor: const Color(0xFF4B4439),
              borderWidth: 2,
              backgroundColor: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Başlık + Budget Used pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Insights',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF4B4439),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF4B4439), width: 2),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.target,
                                size: 14,
                                color: const Color(0xFF4B4439),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$budgetUsedPercentage% of Budget Used',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4B4439),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // 2 sütun: Top Category ve Daily Pace
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Sol taraf - Top Category
                        Expanded(
                          flex: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Top Category',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(0xFF9CA3AF),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                child: Text(
                                  topCategory != null 
                                      ? CategoryIcons.getName(topCategory.key)
                                      : 'No data',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF4B4439),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(width: 16),
                        
                        // Sağ taraf - Daily Pace
                        Expanded(
                          flex: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Pace',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(0xFF9CA3AF),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                child: Text(
                                  '\$${dailyPace.toStringAsFixed(0)}/day to stay on track',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF4B4439),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showPeriodSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Zaman Dilimi Seç'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Bu Ay'),
              onTap: () {
                setState(() {
                  _selectedPeriod = 'this_month';
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Geçen Ay'),
              onTap: () {
                setState(() {
                  _selectedPeriod = 'last_month';
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Özel Tarih'),
              onTap: () {
                Navigator.pop(context);
                _showDatePicker(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDatePicker(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _selectedPeriod = 'custom';
      });
    }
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
}

// Ruled paper background painter
class _RuledPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE6DACC).withOpacity(0.3)
      ..strokeWidth = 0.5;

    // Horizontal lines
    for (double y = 40; y < size.height; y += 20) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    // Left margin line
    canvas.drawLine(
      const Offset(40, 0),
      Offset(40, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Dashed border painter
class DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4B4439).withOpacity(0.3)
      ..strokeWidth = 1.0;

    const double dashWidth = 5.0;
    const double dashSpace = 3.0;
    double startX = 0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

