import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/category_icons.dart';
import '../../domain/entities/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/notebook_app_bar.dart';
import '../widgets/notebook_card.dart';
import '../widgets/notebook_text_field.dart';

class SpendingViewPage extends ConsumerStatefulWidget {
  const SpendingViewPage({super.key});

  @override
  ConsumerState<SpendingViewPage> createState() => _SpendingViewPageState();
}

class _SpendingViewPageState extends ConsumerState<SpendingViewPage> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'all';
  DateTimeRange? _selectedDateRange;
  bool _isFilterExpanded = false;
  
  final List<String> _filterCategories = [
    'all',
    'food',
    'transport',
    'shopping',
    'entertainment',
    'health',
    'education',
    'bills',
    'other'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const NotebookAppBar(
        title: 'All Expenses',
        showBackButton: true,
        backgroundColor: Color(0xFFFFF1E3),
        foregroundColor: Color(0xFF706A5F),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF8F3), Color(0xFFF5EFE7)],
          ),
        ),
        child: CustomPaint(
          painter: _RuledPaperPainter(),
          size: Size.infinite,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.paddingMD),
            child: Column(
               children: [
                 _buildFilterSection(),
                 const SizedBox(height: AppDimensions.paddingMD),
                 _buildStatisticsCard(),
                 const SizedBox(height: AppDimensions.paddingMD),
                 _buildExpensesList(),
                 const SizedBox(height: AppDimensions.paddingXXL),
               ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.addExpense),
        backgroundColor: const Color(0xFFC47A3A),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFilterSection() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: NotebookCard(
        borderColor: const Color(0xFF4B4439),
        borderWidth: 2,
        backgroundColor: Colors.white,
        child: Column(
          children: [
            // Top row with search and filter button
            Row(
              children: [
                // Search bar
                Expanded(
                  child: NotebookTextField(
                    controller: _searchController,
                    hint: 'Search expenses...',
                    prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF706A5F)),
                    onChanged: (value) => setState(() {}),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF4B4439),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                 // Filter button
                 GestureDetector(
                   onTap: _toggleFilter,
                   child: Container(
                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                     decoration: BoxDecoration(
                       color: const Color(0xFFEAD7BF),
                       borderRadius: BorderRadius.circular(12),
                       border: Border.all(
                         color: const Color(0xFF4B4439).withOpacity(0.3),
                         width: 1,
                       ),
                     ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedRotation(
                          turns: _isFilterExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Icon(
                            Icons.tune,
                            size: 18,
                            color: const Color(0xFF4B4439),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Filtrele',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B4439),
                          ),
                        ),
                        if (_hasActiveFilters()) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFFC47A3A),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
             // Expandable filter options
             AnimatedSize(
               duration: const Duration(milliseconds: 300),
               curve: Curves.easeInOut,
               child: _isFilterExpanded ? Column(
                children: [
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFF4B4439), thickness: 0.5),
                  const SizedBox(height: 16),
                  
                  // Category filter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.category, size: 16, color: Color(0xFF706A5F)),
                          const SizedBox(width: 8),
                          const Text(
                            'Category',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF706A5F),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _filterCategories.map((category) {
                          final isSelected = _selectedCategory == category;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedCategory = category),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFEAD7BF) : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                                border: isSelected 
                                    ? null 
                                    : Border.all(
                                        color: const Color(0xFF4B4439).withOpacity(0.4),
                                        width: 1,
                                      ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (category != 'all') ...[
                                    Icon(
                                      CategoryIcons.getIcon(category),
                                      size: 14,
                                      color: const Color(0xFF4B4439),
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    category == 'all' ? 'All' : CategoryIcons.getName(category),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF4B4439),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Date range filter
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.date_range, size: 16, color: Color(0xFF706A5F)),
                          const SizedBox(width: 8),
                          const Text(
                            'Date Range',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF706A5F),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _showDateRangePicker,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF9F7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF4B4439).withOpacity(0.4),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: Color(0xFF706A5F),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _selectedDateRange == null
                                      ? 'Select date range'
                                      : '${_formatDate(_selectedDateRange!.start)} - ${_formatDate(_selectedDateRange!.end)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: _selectedDateRange == null 
                                        ? const Color(0xFF837C72) 
                                        : const Color(0xFF5F594E),
                                    fontWeight: _selectedDateRange == null 
                                        ? FontWeight.w400 
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (_selectedDateRange != null)
                                GestureDetector(
                                  onTap: () => setState(() => _selectedDateRange = null),
                                  child: const Icon(
                                    Icons.clear,
                                    size: 16,
                                    color: Color(0xFF706A5F),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Clear filters button
                  if (_hasActiveFilters())
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _selectedCategory = 'all';
                            _selectedDateRange = null;
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF706A5F)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Clear All Filters',
                          style: TextStyle(
                            color: Color(0xFF706A5F),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ) : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Consumer(
      builder: (context, ref, _) {
        final expensesAsync = ref.watch(allExpensesProvider);
        
        return expensesAsync.when(
          data: (expenses) {
            final filteredExpenses = _filterExpenses(expenses);
            final totalAmount = filteredExpenses.fold<double>(
              0.0,
              (sum, expense) => sum + expense.amount,
            );
            final avgAmount = filteredExpenses.isEmpty ? 0.0 : totalAmount / filteredExpenses.length;
            final maxAmount = filteredExpenses.isEmpty ? 0.0 : 
                filteredExpenses.map((e) => e.amount).reduce((a, b) => a > b ? a : b);
            
            return NotebookCard(
              borderColor: const Color(0xFF4B4439),
              borderWidth: 2,
              backgroundColor: Colors.white,
              borderBottomExtraWidth: 1.5,
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.analytics, size: 16, color: Color(0xFF706A5F)),
                      const SizedBox(width: 8),
                      const Text(
                        'Statistics',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF4B4439),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.paddingMD),
                  CustomPaint(
                    painter: DashedBorderPainter(
                      color: const Color(0xFF4B4439),
                      strokeWidth: 2.0,
                      dashWidth: 5.0,
                      dashSpace: 3.0,
                      borderRadius: 12.0,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatItem('Total', '\$${totalAmount.toStringAsFixed(2)}'),
                              ),
                              Expanded(
                                child: _buildStatItem('Count', '${filteredExpenses.length}'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatItem('Average', '\$${avgAmount.toStringAsFixed(2)}'),
                              ),
                              Expanded(
                                child: _buildStatItem('Highest', '\$${maxAmount.toStringAsFixed(2)}'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text('Error: $error'),
        );
      },
     );
   }



  Widget _buildStatItem(String label, String value) {
   return Column(
     mainAxisSize: MainAxisSize.min,
     children: [
       Text(
         value,
         style: const TextStyle(
           fontSize: 16,
           fontWeight: FontWeight.w800,
           color: Color(0xFF5F594E),
         ),
       ),
       const SizedBox(height: 4),
       Text(
         label,
         style: const TextStyle(
           fontSize: 11,
           color: Color(0xFF706A5F),
           fontWeight: FontWeight.w500,
         ),
       ),
     ],
   );
 }

  Widget _buildExpensesList() {
    return Consumer(
      builder: (context, ref, _) {
        final expensesAsync = ref.watch(allExpensesProvider);
        
        return expensesAsync.when(
          data: (expenses) {
            final filteredExpenses = _filterExpenses(expenses);
            final groupedExpenses = _groupExpensesByDate(filteredExpenses);
            
            if (filteredExpenses.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 48,
                        color: Color(0xFF706A5F),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No expenses found',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF706A5F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Try adjusting your filters',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF837C72),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            
            return Column(
              children: groupedExpenses.entries.map((entry) {
                final date = entry.key;
                final dayExpenses = entry.value;
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      child: Text(
                        _formatDateHeader(date),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF706A5F),
                        ),
                      ),
                    ),
                    ...dayExpenses.map((expense) => Padding(
                      padding: const EdgeInsets.only(bottom: AppDimensions.paddingSM),
                      child: _buildExpenseCard(expense),
                    )),
                    const SizedBox(height: AppDimensions.paddingMD),
                  ],
                );
              }).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text('Error: $error'),
        );
      },
    );
  }

  Widget _buildExpenseCard(Expense expense) {
    return NotebookCard(
      borderColor: const Color(0xFF4B4439),
      borderWidth: 2,
      backgroundColor: Colors.white,
      borderRadius: 16,
      onTap: () => _navigateToExpenseDetail(expense.id),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEAD7BF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF4B4439).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Icon(
              CategoryIcons.getIcon(expense.categoryId),
              size: 20,
              color: const Color(0xFF4B4439),
            ),
          ),
          const SizedBox(width: AppDimensions.paddingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2B2220),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${CategoryIcons.getName(expense.categoryId)} • ${_formatTime(expense.date)}',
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
            '-\$${expense.amount.toStringAsFixed(2)}',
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

  List<Expense> _filterExpenses(List<Expense> expenses) {
    return expenses.where((expense) {
      // Search filter
      if (_searchController.text.isNotEmpty) {
        final query = _searchController.text.toLowerCase();
        if (!expense.title.toLowerCase().contains(query) &&
            !(expense.description?.toLowerCase().contains(query) ?? false)) {
          return false;
        }
      }
      
      // Category filter
      if (_selectedCategory != 'all' && expense.categoryId != _selectedCategory) {
        return false;
      }
      
      // Date range filter
      if (_selectedDateRange != null) {
        final expenseDate = DateTime(expense.date.year, expense.date.month, expense.date.day);
        final startDate = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day);
        final endDate = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day);
        
        if (expenseDate.isBefore(startDate) || expenseDate.isAfter(endDate)) {
          return false;
        }
      }
      
      return true;
    }).toList();
  }

  Map<DateTime, List<Expense>> _groupExpensesByDate(List<Expense> expenses) {
    final Map<DateTime, List<Expense>> grouped = {};
    
    for (final expense in expenses) {
      final date = DateTime(expense.date.year, expense.date.month, expense.date.day);
      grouped[date] = [...(grouped[date] ?? []), expense];
    }
    
    // Sort by date descending
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    
    return Map.fromEntries(sortedEntries);
  }

  bool _hasActiveFilters() {
    return _selectedCategory != 'all' || _selectedDateRange != null;
  }

  void _toggleFilter() {
    setState(() {
      _isFilterExpanded = !_isFilterExpanded;
    });
  }


  void _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange,
    );
    
    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
      });
    }
  }

  void _navigateToExpenseDetail(String expenseId) {
    final uri = Uri(path: AppRoutes.expenseDetail, queryParameters: {'id': expenseId});
    context.push(uri.toString());
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    if (date == today) {
      return 'TODAY';
    } else if (date == yesterday) {
      return 'YESTERDAY';
    } else {
      return '${_getMonthName(date.month)} ${date.day}, ${date.year}'.toUpperCase();
    }
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getMonthName(int month) {
    const months = [
      '', 'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
    ];
    return months[month];
  }
}

// Ruled paper painter for background
class _RuledPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4B4439).withOpacity(0.08)
      ..strokeWidth = 0.5;

    const lineSpacing = 32.0;
    for (double y = lineSpacing; y < size.height; y += lineSpacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Dashed border painter
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;
  final double borderRadius;

  DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashWidth,
    required this.dashSpace,
    this.borderRadius = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final width = size.width;
    final height = size.height;
    final rect = Rect.fromLTWH(0, 0, width, height);

    if (borderRadius > 0) {
      // Draw dashed rounded rectangle
      _drawDashedRoundedRect(canvas, rect, paint);
    } else {
      // Draw dashed rectangle
      _drawDashedRect(canvas, rect, paint);
    }
  }

  void _drawDashedRoundedRect(Canvas canvas, Rect rect, Paint paint) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));
    final path = Path()..addRRect(rrect);
    
    // Create a PathMetrics to get points along the path
    final pathMetrics = path.computeMetrics();
    
    for (final pathMetric in pathMetrics) {
      double distance = 0.0;
      while (distance < pathMetric.length) {
        final double dashEnd = (distance + dashWidth).clamp(0.0, pathMetric.length);
        
        final startTangent = pathMetric.getTangentForOffset(distance);
        final endTangent = pathMetric.getTangentForOffset(dashEnd);
        
        if (startTangent != null && endTangent != null) {
          canvas.drawLine(startTangent.position, endTangent.position, paint);
        }
        
        distance += dashWidth + dashSpace;
      }
    }
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint) {
    // Top border
    _drawDashedLine(
      canvas,
      paint,
      Offset(rect.left, rect.top),
      Offset(rect.right, rect.top),
    );
    
    // Right border
    _drawDashedLine(
      canvas,
      paint,
      Offset(rect.right, rect.top),
      Offset(rect.right, rect.bottom),
    );
    
    // Bottom border
    _drawDashedLine(
      canvas,
      paint,
      Offset(rect.right, rect.bottom),
      Offset(rect.left, rect.bottom),
    );
    
    // Left border
    _drawDashedLine(
      canvas,
      paint,
      Offset(rect.left, rect.bottom),
      Offset(rect.left, rect.top),
    );
  }

  void _drawDashedLine(Canvas canvas, Paint paint, Offset start, Offset end) {
    final double totalLength = (end - start).distance;
    final double dashCount = (totalLength / (dashWidth + dashSpace)).floorToDouble();
    
    for (int i = 0; i < dashCount; i++) {
      final double startDistance = i * (dashWidth + dashSpace);
      final double endDistance = startDistance + dashWidth;
      
      if (startDistance < totalLength) {
        final Offset dashStart = start + (end - start) * (startDistance / totalLength);
        final Offset dashEnd = start + (end - start) * (endDistance.clamp(0, totalLength) / totalLength);
        canvas.drawLine(dashStart, dashEnd, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
