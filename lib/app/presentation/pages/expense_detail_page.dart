import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_routes.dart';
import '../../core/utils/category_icons.dart';
import '../widgets/notebook_app_bar.dart';
import '../widgets/notebook_card.dart';
import '../providers/expense_provider.dart';
import '../providers/auth_provider.dart';
import '../../domain/entities/expense.dart';

class ExpenseDetailScreen extends ConsumerWidget {
  final String expenseId;

  const ExpenseDetailScreen({
    super.key,
    required this.expenseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: NotebookAppBar(
        title: 'Harcama Detayı',
        showBackButton: true,
        backgroundColor: const Color(0xFFFFF1E3),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert,
              color: Color(0xFF706A5F),
            ),
            onSelected: (value) => _handleMenuAction(context, ref, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 16),
                    SizedBox(width: 8),
                    Text('Düzenle'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'duplicate',
                child: Row(
                  children: [
                    Icon(Icons.copy, size: 16),
                    SizedBox(width: 8),
                    Text('Kopyala'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 16, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Sil', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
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
            child: FutureBuilder<Expense?>(
              future: _getExpenseById(ref),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(50),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return _buildErrorState(snapshot.error.toString());
                }

                final expense = snapshot.data;
                if (expense == null) {
                  return _buildNotFoundState();
                }

                return _buildExpenseDetail(context, ref, expense);
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<Expense?> _getExpenseById(WidgetRef ref) async {
    try {
      final repository = ref.read(expenseRepositoryProvider);
      return await repository.getExpenseById(expenseId);
    } catch (e) {
      throw Exception('Harcama yüklenemedi: $e');
    }
  }

  Widget _buildExpenseDetail(BuildContext context, WidgetRef ref, Expense expense) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
         // Ana bilgi kartı
         NotebookCard(
           borderColor: const Color(0xFF4B4439),
           borderWidth: 2,
           borderBottomExtraWidth: 1.5, // Alt border extra kalınlık
           backgroundColor: Colors.white,
           borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
               // Başlık ve miktar
               Row(
                 crossAxisAlignment: CrossAxisAlignment.center,
                 children: [
                   // Kategori icon'u başlık yanında
                   CategoryIcons.buildIconWidget(
                     expense.categoryId,
                     size: 20,
                     withBackground: true,
                   ),
                   const SizedBox(width: 12),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       mainAxisSize: MainAxisSize.min,
                       children: [
                         Text(
                           expense.title,
                           style: const TextStyle(
                             fontSize: 20,
                             fontWeight: FontWeight.w700,
                             color: Color(0xFF2B2220),
                           ),
                         ),
                         const SizedBox(height: 4),
                         Text(
                           _formatDate(expense.date),
                           style: const TextStyle(
                             fontSize: 14,
                             color: Color(0xFF5F594E),
                             fontWeight: FontWeight.w500,
                           ),
                         ),
                       ],
                     ),
                   ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F3F0),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF4B4439),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _formatAmount(expense.amount, expense.currency),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2B2220),
                      ),
                    ),
                  ),
                 ],
               ),
               
               const SizedBox(height: AppDimensions.paddingMD),
               
               // İnce border ayıracı
               Container(
                 width: double.infinity,
                 height: 1,
                 color: const Color(0xFF4B4439).withOpacity(0.2),
               ),
               
               const SizedBox(height: AppDimensions.paddingMD),
              
               // Kategori 
               _buildDetailRow(
                 icon: Icons.label,
                 label: 'Kategori',
                 value: CategoryIcons.getName(expense.categoryId),
               ),
              const SizedBox(height: AppDimensions.paddingSM),

              // Para birimi
              _buildDetailRow(
                icon: Icons.attach_money,
                label: 'Para Birimi',
                value: expense.currency,
              ),
              const SizedBox(height: AppDimensions.paddingSM),

              // Tarih (detaylı)
              _buildDetailRow(
                icon: Icons.calendar_today,
                label: 'Tarih',
                value: _formatDetailedDate(expense.date),
              ),
              const SizedBox(height: AppDimensions.paddingSM),

               // Saat
               _buildDetailRow(
                 icon: Icons.access_time,
                 label: 'Saat',
                 value: _formatTime(expense.date),
               ),
               
               // Açıklama (eğer varsa)
               if (expense.description != null && expense.description!.isNotEmpty) ...[
                 const SizedBox(height: AppDimensions.paddingMD),
                 
                 // İnce border ayıracı
                 Container(
                   width: double.infinity,
                   height: 1,
                   color: const Color(0xFF4B4439).withOpacity(0.2),
                 ),
                 
                 const SizedBox(height: AppDimensions.paddingMD),
                 
                 Row(
                   children: [
                     const Icon(
                       Icons.description,
                       size: 16,
                       color: Color(0xFF706A5F),
                     ),
                     const SizedBox(width: 8),
                     const Text(
                       'Açıklama: ',
                       style: TextStyle(
                         fontSize: 14,
                         color: Color(0xFF706A5F),
                         fontWeight: FontWeight.w600,
                       ),
                     ),
                   ],
                 ),
                 const SizedBox(height: 8),
                 Text(
                   expense.description!,
                   style: const TextStyle(
                     fontSize: 14,
                     color: Color(0xFF5F594E),
                     fontWeight: FontWeight.w500,
                     height: 1.4,
                   ),
                 ),
               ],
            ],
          ),
        ),
        
        const SizedBox(height: AppDimensions.paddingSM),

        // Hedef Bilgileri kartı
        NotebookCard(
          borderColor: const Color(0xFF4B4439),
          borderWidth: 2,
          borderBottomExtraWidth: 1.5, // Alt border extra kalınlık
          backgroundColor: Colors.white,
          borderRadius: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.track_changes,
                    size: 16,
                    color: Color(0xFF706A5F),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Hedef Bilgileri',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2B2220),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingMD),

              // Aylık bütçe durumu
              _buildDetailRow(
                icon: Icons.account_balance_wallet,
                label: 'Aylık Bütçe',
                value: '\$500.00 / \$800.00',
              ),
              const SizedBox(height: AppDimensions.paddingSM),

              // Kategorideki limit
              _buildDetailRow(
                icon: Icons.speed,
                label: 'Kategori Limiti',
                value: '${CategoryIcons.getName(expense.categoryId)} - \$320/\$400',
              ),
              const SizedBox(height: AppDimensions.paddingSM),

              // Kalan miktar
              _buildDetailRow(
                icon: Icons.savings,
                label: 'Kalan Miktar',
                value: '\$280.00 (7 gün kaldı)',
              ),
              const SizedBox(height: AppDimensions.paddingSM),

              // İlerleme çubuğu
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.timeline,
                        size: 16,
                        color: Color(0xFF706A5F),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Bu Ay İlerleme: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF706A5F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '%62.5',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5F594E),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 8,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAD7BF),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: 0.625, // %62.5
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF4B4439),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.paddingMD),
        
        // Eylem butonları (container dışında)
        Row(
          children: [
            // Düzenle butonu
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _editExpense(context),
                icon: const Icon(Icons.edit, size: 16, color: Color(0xFF807A70)),
                label: const Text(
                  'Düzenle',
                  style: TextStyle(
                    color: Color(0xFF807A70),
                    fontSize: 13.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.0,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF746D63), width: 2.0),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            
            // Kopyala butonu  
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _duplicateExpense(context, ref, expense),
                icon: const Icon(Icons.copy, size: 16, color: Color(0xFF807A70)),
                label: const Text(
                  'Kopyala',
                  style: TextStyle(
                    color: Color(0xFF807A70),
                    fontSize: 13.0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.0,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF746D63), width: 2.0),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Sil butonu (tek başına, vurgulu)
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _deleteExpense(context, ref),
            icon: const Icon(Icons.delete, size: 16, color: Colors.white),
            label: const Text(
              'Harcamayı Sil',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.1,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE74C3C), // Notebook temasına uygun yumuşak kırmızı
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: Color(0xFFC0392B), width: 2.0), // Koyu kırmızı border
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ),
        
        // Extra boşluk sayfanın altında
        const SizedBox(height: AppDimensions.paddingXL * 2),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    return NotebookCard(
      borderColor: Colors.red,
      borderWidth: 2,
      backgroundColor: Colors.white,
      borderRadius: 16,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red,
          ),
          const SizedBox(height: AppDimensions.paddingMD),
          const Text(
            'Hata Oluştu',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2B2220),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingSM),
          Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF5F594E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotFoundState() {
    return NotebookCard(
      borderColor: const Color(0xFF4B4439),
      borderWidth: 2,
      backgroundColor: Colors.white,
      borderRadius: 16,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search,
            size: 48,
            color: Color(0xFF706A5F),
          ),
          SizedBox(height: AppDimensions.paddingMD),
          Text(
            'Harcama Bulunamadı',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2B2220),
            ),
          ),
          SizedBox(height: AppDimensions.paddingSM),
          Text(
            'Bu harcama artık mevcut değil veya silinmiş olabilir.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF5F594E),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inDays == 0) {
      return 'Bugün';
    } else if (diff.inDays == 1) {
      return 'Dün';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} gün önce';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  String _formatDetailedDate(DateTime date) {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    const days = [
      'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'
    ];
    
    return '${date.day} ${months[date.month - 1]} ${date.year}, ${days[date.weekday - 1]}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatAmount(double amount, String currency) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF706A5F),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF706A5F),
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF5F594E),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  void _handleMenuAction(BuildContext context, WidgetRef ref, String action) {
    switch (action) {
      case 'edit':
        _editExpense(context);
        break;
      case 'duplicate':
        _duplicateExpense(context, ref, null);
        break;
      case 'delete':
        _deleteExpense(context, ref);
        break;
    }
  }

  void _editExpense(BuildContext context) {
    final uri = Uri(
      path: AppRoutes.editExpense,
      queryParameters: {'id': expenseId},
    );
    context.push(uri.toString());
  }

  void _duplicateExpense(BuildContext context, WidgetRef ref, Expense? expense) async {
    try {
      if (expense == null) {
        final repository = ref.read(expenseRepositoryProvider);
        expense = await repository.getExpenseById(expenseId);
      }
      
      if (expense != null) {
        final uri = Uri(
          path: AppRoutes.addExpense,
          queryParameters: {'duplicate': expense.id},
        );
        context.push(uri.toString());
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Harcama kopyalanamadı: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _deleteExpense(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Harcamayı Sil'),
        content: const Text(
          'Bu harcamayı silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _performDelete(context, ref);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  void _performDelete(BuildContext context, WidgetRef ref) async {
    try {
      final repository = ref.read(expenseRepositoryProvider);
      await repository.deleteExpense(expenseId);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harcama başarıyla silindi'),
            backgroundColor: Colors.green,
          ),
        );
        context.pop(); // Detay sayfasından çık
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

// Kağıt çizgileri painter'ı
class _RuledPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgLinePaint = Paint()
      ..color = const Color(0xFFE6DACC).withOpacity(0.6)
      ..strokeWidth = 1.0;

    const spacing = 24.0;
    for (double y = 8; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bgLinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
