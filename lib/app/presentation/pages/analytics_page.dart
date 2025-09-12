import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_typography.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/category_icons.dart';
import '../widgets/notebook_app_bar.dart';
import '../widgets/notebook_card.dart';
import '../widgets/notebook_bottom_nav.dart';
import '../providers/auth_provider.dart';
import '../providers/analytics_provider.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: NotebookAppBar(
        title: 'Analytics',
        showBackButton: false,
        actions: [
          Icon(
            LucideIcons.chartBar,
            size: 20,
            color: const Color(0xFF4B4439),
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
            SafeArea(
              child: Consumer(
                builder: (context, ref, child) {
                  final analyticsAsync = ref.watch(analyticsProvider);
                  
                  return analyticsAsync.when(
                    data: (analytics) => SingleChildScrollView(
                      padding: const EdgeInsets.all(AppDimensions.paddingMD),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Metrics cards (2x2 grid)
                          _buildMetricsGrid(analytics),
                          const SizedBox(height: AppDimensions.paddingMD),
                          
                          // Category Split (Donut Chart)
                          _buildCategorySplitCard(analytics),
                          const SizedBox(height: AppDimensions.paddingMD),
                          
                          // Weekly Trend (New Design)
                          _buildWeeklyTrendCard(analytics),
                          const SizedBox(height: AppDimensions.paddingMD),
                          
                          // Top Categories
                          _buildTopCategoriesCard(analytics),
                          const SizedBox(height: AppDimensions.paddingXL),
                        ],
                      ),
                    ),
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF4B4439),
                      ),
                    ),
                    error: (error, stack) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                            const Icon(
                              LucideIcons.circleAlert,
                              size: 48,
                              color: Color(0xFF4B4439),
                            ),
                          const SizedBox(height: 16),
                          Text(
                            'Veri yüklenemedi',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4B4439),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            error.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B6358),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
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
            currentIndex: 3, // Analytics index
            backgroundColor: Colors.white,
            onTap: (index) {
              switch (index) {
                case 0:
                  context.go(AppRoutes.home);
                  break;
                case 1:
                  context.go(AppRoutes.addExpense);
                  break;
                case 2:
                  context.go(AppRoutes.budget);
                  break;
                case 3:
                  // Analytics - already here
                  break;
                case 4:
                  // Profile
                  context.go(AppRoutes.profile);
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
                icon: LucideIcons.chartBar,
                activeIcon: LucideIcons.chartBar,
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

  Widget _buildWeeklyTrendCard(AnalyticsData analytics) {
    final days = ['M','T','W','T','F','S','S'];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          top: BorderSide(color: Color(0xFF4B4439), width: 2),
          left: BorderSide(color: Color(0xFF4B4439), width: 2),
          right: BorderSide(color: Color(0xFF4B4439), width: 2),
          bottom: BorderSide(color: Color(0xFF4B4439), width: 4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Weekly Trend',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4B4439),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F6F0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.3), width: 1),
                  ),
                  child: Row(
                    children: const [
                      Icon(LucideIcons.calendarDays, size: 14, color: Color(0xFF4B4439)),
                      SizedBox(width: 6),
                      Text('Last 7 days', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF4B4439))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F6F0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.4), width: 1),
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.4), width: 1),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final data = analytics.last7Days;
                    final maxVal = data.isEmpty ? 0.0 : data.reduce((a,b) => a > b ? a : b);
                    final top = maxVal <= 0 ? 100.0 : maxVal * 1.3;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < 7; i++) ...[
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  height: top == 0 ? 0 : (data[i] / top) * 70,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0C9A7),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.5), width: 1),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  days[i],
                                  style: const TextStyle(fontSize: 10, color: Color(0xFF6B6358), fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          if (i != 6) const SizedBox(width: 6),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD8C9B4),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.3), width: 1),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (analytics.weeklyBudgetUsedPercent.clamp(0, 100)) / 100.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFB89B6B),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Weekly budget used',
                        style: TextStyle(fontSize: 11, color: Color(0xFF6B6358), fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${analytics.weeklyBudgetUsedPercent.clamp(0, 100).toStringAsFixed(0)}%',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF4B4439)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(AnalyticsData analytics) {
    final currencyFormat = NumberFormat.currency(symbol: '₺', decimalDigits: 0);
    
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildMetricCard(
              'This Month Spend', 
              currencyFormat.format(analytics.thisMonthSpend), 
              'vs last month'
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildMetricCard(
              'Daily Average', 
              currencyFormat.format(analytics.dailyAverage), 
              'per day'
            )),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildMetricCard(
              'Top Category', 
              analytics.topCategory, 
              'highest spending'
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildMetricCard(
              'Budget Used', 
              '${analytics.budgetUsed.toStringAsFixed(0)}%', 
              'of planned budget'
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, String subtitle) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF4B4439),
            width: 2,
          ),
          left: BorderSide(
            color: const Color(0xFF4B4439),
            width: 2,
          ),
          right: BorderSide(
            color: const Color(0xFF4B4439),
            width: 2,
          ),
          bottom: BorderSide(
            color: const Color(0xFF4B4439),
            width: 4, // Extra kalınlık sadece alttan
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B6358),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF4B4439),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 9,
                color: Color(0xFF9CA3AF),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySplitCard(AnalyticsData analytics) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF4B4439),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  LucideIcons.chartBar,
                  size: 18,
                  color: const Color(0xFF4B4439),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Category Split',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B4439),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Horizontal Bar Chart
            SizedBox(
              height: 160,
              child: SfCartesianChart(
                backgroundColor: Colors.transparent,
                primaryXAxis: CategoryAxis(
                  isVisible: true,
                  axisLine: const AxisLine(width: 0),
                  majorGridLines: const MajorGridLines(width: 0),
                  majorTickLines: const MajorTickLines(width: 0),
                  labelStyle: const TextStyle(
                    color: Color(0xFF4B4439),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                primaryYAxis: NumericAxis(
                  isVisible: false,
                  minimum: 0,
                ),
                series: <CartesianSeries>[
                  BarSeries<CategoryAnalytics, String>(
                    dataSource: analytics.categorySplit,
                    xValueMapper: (CategoryAnalytics data, _) => data.categoryName,
                    yValueMapper: (CategoryAnalytics data, _) => data.amount,
                    pointColorMapper: (CategoryAnalytics data, _) => data.color,
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      textStyle: TextStyle(
                        color: Color(0xFF4B4439),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    dataLabelMapper: (CategoryAnalytics data, _) => '${data.percentage.toStringAsFixed(0)}%',
                    borderRadius: BorderRadius.circular(3),
                    animationDuration: 1000,
                    animationDelay: 100,
                  ),
                ],
                plotAreaBorderWidth: 0,
                borderWidth: 0,
                tooltipBehavior: TooltipBehavior(
                  enable: true,
                  color: const Color(0xFF4B4439),
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  borderColor: Colors.white,
                  borderWidth: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAD7BF).withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF4B4439).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14,
            color: const Color(0xFF4B4439),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B6358),
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B4439),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopCategoriesCard(AnalyticsData analytics) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          top: BorderSide(
            color: const Color(0xFF4B4439),
            width: 2,
          ),
          left: BorderSide(
            color: const Color(0xFF4B4439),
            width: 2,
          ),
          right: BorderSide(
            color: const Color(0xFF4B4439),
            width: 2,
          ),
          bottom: BorderSide(
            color: const Color(0xFF4B4439),
            width: 4, // Extra kalınlık sadece alttan
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Categories',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4B4439),
              ),
            ),
            const SizedBox(height: 16),
            ...analytics.topCategories.map((category) {
              return _buildCategoryItem(
                category.categoryName,
                NumberFormat.currency(symbol: '₺', decimalDigits: 0).format(category.amount),
                '${category.percentage.toStringAsFixed(0)}%',
                CategoryIcons.getIcon(category.categoryId),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(String name, String amount, String percentage, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFEAD7BF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF4B4439).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              size: 18,
              color: const Color(0xFF4B4439),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B4439),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$amount • $percentage',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B6358),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            '-$amount',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4B4439),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildLegend(List<CategoryAnalytics> categories) {
    final currencyFormat = NumberFormat.currency(symbol: '₺', decimalDigits: 0);
    
    if (categories.isEmpty) {
      return const Center(
        child: Text(
          'Veri yok',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF6B6358),
          ),
        ),
      );
    }
    
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: categories.map((category) {
        return _buildLegendItem(
          category.categoryName,
          currencyFormat.format(category.amount),
          '${category.percentage.toStringAsFixed(0)}%',
          category.color,
        );
      }).toList(),
    );
  }

  Widget _buildLegendItem(String label, String amount, String percentage, Color color) {
    return SizedBox(
      width: 140,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFF4B4439).withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4B4439),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$amount • $percentage',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFF6B6358),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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

