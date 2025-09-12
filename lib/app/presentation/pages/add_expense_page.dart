import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/category_icons.dart';
import '../../core/constants/app_routes.dart';
import '../widgets/notebook_app_bar.dart';
import '../widgets/notebook_card.dart';
import '../widgets/notebook_text_field.dart';
import '../widgets/notebook_button.dart';
import '../providers/expense_provider.dart';
import '../providers/auth_provider.dart';
import '../../domain/entities/expense.dart';
import 'package:go_router/go_router.dart';

class AddExpensePage extends ConsumerStatefulWidget {
  final String? expenseId;
  final String? duplicateId;
  
  const AddExpensePage({super.key, this.expenseId, this.duplicateId});

  @override
  ConsumerState<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends ConsumerState<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedCategory = 'food';
  String _selectedCurrency = 'USD';
  DateTime _selectedDate = DateTime.now();
  bool _showAllCategories = false;
  
  final List<String> _categories = [
    'food',
    'transport',
    'shopping',
    'entertainment',
    'health',
    'education',
    'bills',
    'other'
  ];
  
  final List<String> _currencies = ['USD', 'EUR', 'TRY', 'GBP'];
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.expenseId != null) {
      _loadExpenseData();
    } else if (widget.duplicateId != null) {
      _loadExpenseDataForDuplicate();
    }
  }

  Future<void> _loadExpenseData() async {
    if (widget.expenseId == null) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final repository = ref.read(expenseRepositoryProvider);
      final expense = await repository.getExpenseById(widget.expenseId!);
      
      if (expense != null && mounted) {
        setState(() {
          _titleController.text = expense.title;
          _amountController.text = expense.amount.toString();
          _descriptionController.text = expense.description ?? '';
          _selectedCategory = expense.categoryId;
          _selectedCurrency = expense.currency;
          _selectedDate = expense.date;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Harcama bilgileri yüklenemedi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadExpenseDataForDuplicate() async {
    if (widget.duplicateId == null) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      final repository = ref.read(expenseRepositoryProvider);
      final expense = await repository.getExpenseById(widget.duplicateId!);
      
      if (expense != null && mounted) {
        setState(() {
          _titleController.text = expense.title;
          _amountController.text = expense.amount.toString();
          _descriptionController.text = expense.description ?? '';
          _selectedCategory = expense.categoryId;
          _selectedCurrency = expense.currency;
          _selectedDate = DateTime.now(); // Yeni tarih - bugün
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Harcama bilgileri yüklenemedi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4B4439), // Notebook koyu gri
              onPrimary: Colors.white,
              surface: Colors.white, // Beyaz arka plan
              onSurface: Color(0xFF4B4439), // Koyu gri text
              secondary: Color(0xFF4B4439), // Notebook gri
              onSecondary: Colors.white,
            ),
            textTheme: Theme.of(context).textTheme.copyWith(
              headlineLarge: AppTypography.h4.copyWith(
                color: const Color(0xFF4B4439), // Notebook koyu gri
                fontWeight: FontWeight.bold,
              ),
              titleMedium: AppTypography.bodyLarge.copyWith(
                color: const Color(0xFF4B4439), // Notebook koyu gri
                fontWeight: FontWeight.w600,
              ),
              bodyMedium: AppTypography.bodyMedium.copyWith(
                color: const Color(0xFF4B4439), // Notebook koyu gri
              ),
            ),
            cardTheme: CardThemeData(
              color: Colors.white, // Beyaz kart arka planı
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                side: const BorderSide(
                  color: Color(0xFF4B4439), // Notebook koyu gri border
                  width: 2.0,
                ),
              ),
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.largeRadius),
              ),
              elevation: 0,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4B4439), // Notebook koyu gri
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                ),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF4B4439), // Notebook koyu gri
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFFFAF9F7), // Notebook açık bej
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                borderSide: const BorderSide(
                  color: Color(0xFF4B4439), // Notebook koyu gri
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                borderSide: const BorderSide(
                  color: Color(0xFF4B4439), // Notebook koyu gri
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimensions.mediumRadius),
                borderSide: const BorderSide(
                  color: Color(0xFF4B4439), // Notebook koyu gri
                  width: 2,
                ),
              ),
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                elevation: 2,
                child: Container(
                  constraints: const BoxConstraints(
                    maxWidth: 400,
                    maxHeight: 500,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF4B4439),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: child!,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveExpense() async {
    // Sadece zorunlu alanları kontrol et (Başlık ve Tutar)
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Başlık gerekli!')),
      );
      return;
    }
    
    if (_amountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tutar gerekli!')),
      );
      return;
    }
    
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli bir tutar girin!')),
      );
      return;
    }

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kullanıcı giriş yapmamış')),
        );
        return;
      }

      final expenseRepository = ref.read(expenseRepositoryProvider);
      
      final expense = Expense(
        id: '', // Firestore otomatik ID oluşturacak
        title: _titleController.text.trim(),
        amount: amount,
        categoryId: _selectedCategory.isNotEmpty ? _selectedCategory : 'Diğer',
        description: _descriptionController.text.trim(),
        date: _selectedDate,
        currency: _selectedCurrency,
        userId: user.uid,
      );

      await expenseRepository.addExpense(expense);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Harcama başarıyla eklendi!')),
        );
        context.go(AppRoutes.home);
      }
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: NotebookAppBar(
        title: 'Harcama Ekle',
        showBackButton: true,
        onBackPressed: () => context.go(AppRoutes.home),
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
            Positioned.fill(child: CustomPaint(painter: _RuledPaperPainter())),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NotebookCard(
                      backgroundColor: Colors.white,
                      borderColor: const Color(0xFF4B4439),
                      borderWidth: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.receipt_long, size: 18, color: Color(0xFF4B4439)),
                                SizedBox(width: 8),
                                Text('Expense Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF4B4439))),
                              ],
                            ),
                            const SizedBox(height: 16),
                            NotebookTextField(
                              controller: _titleController,
                              label: 'Başlık',
                              hint: 'Örn: Market alışverişi',
                              fillColor: const Color(0xFFFAF9F7),
                              borderColor: const Color(0xFF4B4439).withOpacity(0.4),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: NotebookTextField(
                                    controller: _amountController,
                                    label: 'Tutar',
                                    hint: '0.00',
                                    keyboardType: TextInputType.number,
                                    fillColor: const Color(0xFFFAF9F7),
                                    borderColor: const Color(0xFF4B4439).withOpacity(0.4),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 110,
                                  child: NotebookDropdownField<String>(
                                    label: 'Para',
                                    value: _selectedCurrency,
                                    items: _currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                                    onChanged: (v) => setState(() => _selectedCurrency = v!),
                                    fillColor: const Color(0xFFFAF9F7),
                                    borderColor: const Color(0xFF4B4439).withOpacity(0.4),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Text('Kategori', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF4B4439))),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => setState(() => _showAllCategories = !_showAllCategories),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF4B4439).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: AnimatedRotation(
                                      turns: _showAllCategories ? 0.5 : 0,
                                      duration: const Duration(milliseconds: 500),
                                      curve: Curves.easeInOutCubic,
                                      child: const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF4B4439)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.easeInOutCubic,
                              child: _showAllCategories
                                  ? Wrap(
                                      key: const ValueKey('all_cats'),
                                      spacing: 8,
                                      runSpacing: 8,
                                      alignment: WrapAlignment.center,
                                      children: CategoryIcons.getAllCategories().map((c) => _categoryChip(c)).toList(),
                                    )
                                  : Column(
                                      key: const ValueKey('compact_cats'),
                                      children: [
                                        Row(children: [Expanded(child: _categoryChip('food')), const SizedBox(width: 8), Expanded(child: _categoryChip('transport'))]),
                                        const SizedBox(height: 8),
                                        Row(children: [Expanded(child: _categoryChip('shopping')), const SizedBox(width: 8), Expanded(child: _categoryChip('education'))]),
                                      ],
                                    ),
                            ),
                            const SizedBox(height: 12),
                            const SizedBox(height: 16),
                            InkWell(
                              onTap: _selectDate,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Tarih', border: OutlineInputBorder(), filled: true, fillColor: Color(0xFFFAF9F7), suffixIcon: Icon(Icons.calendar_today),
                                ),
                                child: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}', style: const TextStyle(fontSize: 15)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            NotebookTextField(
                              controller: _descriptionController,
                              label: 'Notlar (opsiyonel)',
                              hint: 'Ek notlar...',
                              maxLines: 3,
                              fillColor: const Color(0xFFFAF9F7),
                              borderColor: const Color(0xFF4B4439).withOpacity(0.4),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.go(AppRoutes.home),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF4B4439), width: 2),
                              backgroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                              minimumSize: const Size.fromHeight(50),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                            child: const Text(
                              'İptal',
                              style: TextStyle(
                                color: Color(0xFF4B4439),
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _saveExpense,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4B4439),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: Color(0xFF4B4439), width: 2)),
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                              minimumSize: const Size.fromHeight(50),
                              elevation: 1.5,
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                            child: Text(
                              widget.expenseId != null ? 'Güncelle' : 'Kaydet',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(String category) {
    final bool isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4B4439) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF4B4439), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CategoryIcons.getIcon(category),
              size: 16,
              color: isSelected ? Colors.white : const Color(0xFF4B4439),
            ),
            const SizedBox(width: 6),
            Text(
              CategoryIcons.getName(category),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF4B4439),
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

