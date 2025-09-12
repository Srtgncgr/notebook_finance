import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'presentation/providers/auth_provider.dart';
import 'core/constants/app_dimensions.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_typography.dart';
import 'presentation/widgets/notebook_card.dart';
import 'presentation/widgets/notebook_text_field.dart';
import 'presentation/widgets/notebook_button.dart';
import 'presentation/widgets/notebook_app_bar.dart';
import 'presentation/widgets/notebook_bottom_nav.dart';
import 'core/constants/app_routes.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/add_expense_page.dart';
import 'presentation/pages/analytics_page.dart';
import 'presentation/pages/expense_detail_page.dart' as expense_detail;
import 'presentation/pages/spending_view_page.dart';
import 'presentation/pages/budget_page.dart';
import 'data/services/auth_service.dart';
import 'presentation/providers/usecase_providers.dart';
import 'presentation/providers/category_budget_provider.dart';
import 'domain/entities/category_budget.dart';

// Router Provider
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  
  return GoRouter(
    initialLocation: AppRoutes.splash,
    redirect: (context, state) {
      final isLoggedIn = authState.when(
        data: (user) => user != null,
        loading: () => false,
        error: (_, __) => false,
      );
      
      final isAuthRoute = state.uri.path.startsWith('/login') || 
                         state.uri.path.startsWith('/register') ||
                         state.uri.path.startsWith('/forgot-password');
      
      // Authentication kontrolü - geçici olarak devre dışı
      // if (!isLoggedIn && !isAuthRoute) {
      //   return AppRoutes.login;
      // }
      
      // if (isLoggedIn && isAuthRoute) {
      //   return AppRoutes.home;
      // }
      
      return null;
    },
    routes: [
      // Splash Route
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      
      // Auth Routes
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      
      // Main App Routes
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.addExpense,
        builder: (context, state) {
          final duplicateId = state.uri.queryParameters['duplicate'];
          return AddExpensePage(duplicateId: duplicateId);
        },
      ),
      GoRoute(
        path: AppRoutes.editExpense,
        builder: (context, state) {
          final expenseId = state.uri.queryParameters['id'];
          if (expenseId == null) {
            return const Scaffold(
              body: Center(
                child: Text('Expense ID not found'),
              ),
            );
          }
          return EditExpenseScreen(expenseId: expenseId);
        },
      ),
      GoRoute(
        path: AppRoutes.expenseDetail,
        builder: (context, state) {
          final expenseId = state.uri.queryParameters['id'];
          if (expenseId == null) {
            return const Scaffold(
              body: Center(
                child: Text('Expense ID not found'),
              ),
            );
          }
          return expense_detail.ExpenseDetailScreen(expenseId: expenseId);
        },
      ),
      GoRoute(
        path: AppRoutes.spendingView,
        builder: (context, state) => const SpendingViewPage(),
      ),
      
      // Category Routes
      GoRoute(
        path: AppRoutes.categories,
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.addCategory,
        builder: (context, state) => const AddCategoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.editCategory,
        builder: (context, state) {
          final categoryId = state.uri.queryParameters['id'];
          return EditCategoryScreen(categoryId: categoryId!);
        },
      ),
      
      // Budget Routes
      GoRoute(
        path: AppRoutes.budget,
        builder: (context, state) => const BudgetPage(),
      ),
      GoRoute(
        path: AppRoutes.addBudget,
        builder: (context, state) => const AddBudgetScreen(),
      ),
      GoRoute(
        path: AppRoutes.editBudget,
        builder: (context, state) {
          final budgetId = state.uri.queryParameters['id'];
          return EditBudgetScreen(budgetId: budgetId!);
        },
      ),
      GoRoute(
        path: AppRoutes.budgetPlanning,
        builder: (context, state) => const BudgetPlanningScreen(),
      ),
      GoRoute(
        path: AppRoutes.goals,
        builder: (context, state) => const GoalsScreen(),
      ),
      GoRoute(
        path: AppRoutes.recurringExpenses,
        builder: (context, state) => const RecurringExpensesScreen(),
      ),
      GoRoute(
        path: AppRoutes.reports,
        builder: (context, state) => const ReportsScreen(),
      ),
      
      // Analytics Routes
      GoRoute(
        path: AppRoutes.analytics,
        builder: (context, state) => const AnalyticsPage(),
      ),
      GoRoute(
        path: AppRoutes.monthlyReport,
        builder: (context, state) => const MonthlyReportScreen(),
      ),
      GoRoute(
        path: AppRoutes.yearlyReport,
        builder: (context, state) => const YearlyReportScreen(),
      ),
      
      // Settings Routes
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const PrivacyScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const TermsScreen(),
      ),
    ],
  );
});

// Splash Screen
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _hasNavigated = false;
  
  @override
  void initState() {
    super.initState();
    // 5 saniye sonra otomatik login'e git (auth state değişimi için daha fazla zaman)
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && !_hasNavigated) {
        print('Timeout - navigating to login');
        _navigateToLogin();
      }
    });
  }
  
  void _navigateToLogin() {
    if (!_hasNavigated && mounted) {
      _hasNavigated = true;
      context.go(AppRoutes.login);
    }
  }
  
  void _navigateToHome() {
    if (!_hasNavigated && mounted) {
      _hasNavigated = true;
      context.go(AppRoutes.home);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    
    // İlk yüklemede de kontrol et
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hasNavigated) return;
      
      authState.when(
        data: (user) {
          if (user != null) {
            print('Initial auth check: User found, navigating to home');
            _navigateToHome();
          }
        },
        loading: () => print('Initial auth check: Loading...'),
        error: (error, stack) => print('Initial auth check: Error $error'),
      );
    });
    
    // Auth durumunu dinle ve yönlendir
    ref.listen(authStateProvider, (previous, next) {
      if (!mounted || _hasNavigated) return;
      
      print('Auth state changed: $next');
      next.when(
        data: (user) {
          print('User data: $user');
          if (user != null) {
            print('Navigating to home');
            _navigateToHome();
          } else if (previous?.hasValue == true && previous?.value != null) {
            // Sadece önceden giriş yapmış kullanıcı çıkış yaptıysa login'e yönlendir
            print('User logged out, navigating to login');
            _navigateToLogin();
          }
        },
        loading: () {
          print('Auth loading...');
        },
        error: (error, stack) {
          print('Auth error: $error');
          _navigateToLogin();
        },
      );
    });
    
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.backgroundGradient,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.book,
                size: 80,
                color: Color(0xFF706A5F),
              ),
              SizedBox(height: 24),
              Text(
                'Notebook Finance',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF706A5F),
                ),
              ),
              SizedBox(height: 16),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF706A5F)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!mounted) return;
    
    ref.read(isLoadingProvider.notifier).state = true;
    ref.read(errorMessageProvider.notifier).state = null;
    
    try {
      final authService = ref.read(authServiceProvider);
      final result = await authService.signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      if (result != null && mounted) {
        // Auth state değişecek, SplashScreen otomatik yönlendirecek
        context.go(AppRoutes.splash);
      } else if (mounted) {
        ref.read(errorMessageProvider.notifier).state = 'Giriş başarısız. Lütfen bilgilerinizi kontrol edin.';
      }
    } catch (e) {
      if (mounted) {
        ref.read(errorMessageProvider.notifier).state = 'Bir hata oluştu: $e';
      }
    } finally {
      if (mounted) {
        ref.read(isLoadingProvider.notifier).state = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isLoadingProvider);
    final errorMessage = ref.watch(errorMessageProvider);
    
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const NotebookAppBar(
        title: 'Notebook Finance',
        showBackButton: true,
        centerTitle: false,
        foregroundColor: Color(0xFF706A5F),
      ),
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: AppColors.backgroundGradient,
                  ),
                ),
              ),
            ),
            Positioned.fill(child: CustomPaint(painter: _LoginRuledPaperPainter())),
            LayoutBuilder(
              builder: (context, viewport) {
                final screenHeight = MediaQuery.of(context).size.height;
                final topPad = MediaQuery.of(context).padding.top;
                final bottomPad = MediaQuery.of(context).padding.bottom;
                const appBarHeight = kToolbarHeight; // approximate NotebookAppBar height
                final minContentHeight = screenHeight - topPad - bottomPad - appBarHeight;
                final shouldScroll = minContentHeight > viewport.maxHeight;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.paddingLG),
                  physics: shouldScroll
                      ? const BouncingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: minContentHeight),
                    child: Align(
                      alignment: const Alignment(0, -0.30),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: NotebookCard(
                          borderColor: const Color(0xFF4B4439),
                          borderWidth: 2,
                          borderBottomExtraWidth: 1.5,
                          backgroundColor: const Color(0xFFFEF9F2),
                          elevation: 0,
                          margin: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
                          padding: const EdgeInsets.all(AppDimensions.paddingLG),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Giriş Yap',
                                  style: AppTypography.h5.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.foreground,
                                  ),
                                ),
                                const SizedBox(height: AppDimensions.paddingLG),
                                NotebookTextField(
                                  label: 'E-posta',
                                  hint: 'you@example.com',
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return 'E-posta gerekli';
                                    if (!v.contains('@')) return 'Geçerli bir e-posta girin';
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppDimensions.paddingMD),
                                NotebookTextField(
                                  label: 'Şifre',
                                  hint: '••••••••',
                                  controller: _passwordController,
                                  obscureText: true,
                                  validator: (v) {
                                    if (v == null || v.isEmpty) return 'Şifre gerekli';
                                    if (v.length < 6) return 'En az 6 karakter';
                                    return null;
                                  },
                                ),
                                if (errorMessage != null) ...[
                                  const SizedBox(height: AppDimensions.paddingMD),
                                  Container(
                                    padding: const EdgeInsets.all(AppDimensions.paddingMD),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      border: Border.all(color: Colors.red.shade200),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      errorMessage,
                                      style: TextStyle(
                                        color: Colors.red.shade700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AppDimensions.paddingLG),
                                SizedBox(
                                  height: 48,
                                  child: OutlinedButton(
                                    onPressed: isLoading ? null : _onSubmit,
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: const Color(0xFFFFF9F2),
                                      side: const BorderSide(color: Color(0xFF4B4439), width: 2.0),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      padding: const EdgeInsets.symmetric(horizontal: 16),
                                    ),
                                    child: isLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A1A1A)),
                                            ),
                                          )
                                        : const Text(
                                            'Giriş Yap',
                                            style: TextStyle(
                                              color: Color(0xFF1A1A1A),
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: AppDimensions.paddingMD),
                                Center(
                                  child: Wrap(
                                    alignment: WrapAlignment.center,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    spacing: 12,
                                    children: [
                                      TextButton(
                                        onPressed: () => context.go(AppRoutes.forgotPassword),
                                        child: const Text(
                                          'Şifremi Unuttum',
                                          style: TextStyle(fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      Wrap(
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        spacing: 4,
                                        children: [
                                          const Text('Hesabın yok mu? '),
                                          GestureDetector(
                                            onTap: () => context.go(AppRoutes.register),
                                            child: const Text(
                                              'Kayıt Ol',
                                              style: TextStyle(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginRuledPaperPainter extends CustomPainter {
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

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _pass2Controller = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    _pass2Controller.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    ref.read(isLoadingProvider.notifier).state = true;
    ref.read(errorMessageProvider.notifier).state = null;
    
    try {
      final authService = ref.read(authServiceProvider);
      final result = await authService.signUpWithEmail(
        _emailController.text.trim(),
        _passController.text,
      );
      
      if (result != null) {
        if (!mounted) return;
        context.go(AppRoutes.home);
      } else {
        ref.read(errorMessageProvider.notifier).state = 'Kayıt başarısız. Lütfen bilgilerinizi kontrol edin.';
      }
    } catch (e) {
      ref.read(errorMessageProvider.notifier).state = 'Bir hata oluştu: $e';
    } finally {
      ref.read(isLoadingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isLoadingProvider);
    final errorMessage = ref.watch(errorMessageProvider);
    
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const NotebookAppBar(
        title: 'Notebook Finance',
        showBackButton: true,
        centerTitle: false,
        foregroundColor: Color(0xFF706A5F),
      ),
      body: SizedBox.expand(
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: AppColors.backgroundGradient,
                  ),
                ),
              ),
            ),
            Positioned.fill(child: CustomPaint(painter: _LoginRuledPaperPainter())),
            SafeArea(
              top: false,
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingLG),
                child: Builder(
                  builder: (context) {
                    final screenHeight = MediaQuery.of(context).size.height;
                    final topPad = MediaQuery.of(context).padding.top;
                    final bottomPad = MediaQuery.of(context).padding.bottom;
                    const appBarHeight = kToolbarHeight;
                    final minContentHeight = screenHeight - topPad - bottomPad - appBarHeight;

                    return ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minContentHeight),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: NotebookCard(
                            borderColor: const Color(0xFF4B4439),
                            borderWidth: 2,
                            borderBottomExtraWidth: 1.5,
                            backgroundColor: const Color(0xFFFEF9F2),
                            elevation: 0,
                            margin: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
                            padding: const EdgeInsets.all(AppDimensions.paddingLG),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Kayıt Ol',
                                    style: AppTypography.h5.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.foreground,
                                    ),
                                  ),
                                  const SizedBox(height: AppDimensions.paddingLG),
                                  NotebookTextField(
                                    label: 'E-posta',
                                    hint: 'you@example.com',
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (v) {
                                      if (v == null || v.isEmpty) return 'E-posta gerekli';
                                      if (!v.contains('@')) return 'Geçerli bir e-posta girin';
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: AppDimensions.paddingMD),
                                  NotebookTextField(
                                    label: 'Şifre',
                                    hint: '••••••••',
                                    controller: _passController,
                                    obscureText: true,
                                    validator: (v) {
                                      if (v == null || v.isEmpty) return 'Şifre gerekli';
                                      if (v.length < 6) return 'En az 6 karakter';
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: AppDimensions.paddingMD),
                                  NotebookTextField(
                                    label: 'Şifre (tekrar)',
                                    hint: '••••••••',
                                    controller: _pass2Controller,
                                    obscureText: true,
                                    validator: (v) {
                                      if (v == null || v.isEmpty) return 'Şifre gerekli';
                                      if (v != _passController.text) return 'Şifreler eşleşmiyor';
                                      return null;
                                    },
                                  ),
                                  if (errorMessage != null) ...[
                                    const SizedBox(height: AppDimensions.paddingMD),
                                    Container(
                                      padding: const EdgeInsets.all(AppDimensions.paddingMD),
                                      decoration: BoxDecoration(
                                        color: Colors.red.shade50,
                                        border: Border.all(color: Colors.red.shade200),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        errorMessage,
                                        style: TextStyle(
                                          color: Colors.red.shade700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: AppDimensions.paddingLG),
                                  SizedBox(
                                    height: 48,
                                    child: OutlinedButton(
                                      onPressed: isLoading ? null : _onSubmit,
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: const Color(0xFFFFF9F2),
                                        side: const BorderSide(color: Color(0xFF4B4439), width: 2.0),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(24),
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                      ),
                                      child: isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A1A1A)),
                                              ),
                                            )
                                          : const Text(
                                              'Kayıt Ol',
                                              style: TextStyle(
                                                color: Color(0xFF1A1A1A),
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: AppDimensions.paddingMD),
                                  Center(
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 8,
                                      children: [
                                        const Text('Zaten hesabın var mı? '),
                                        GestureDetector(
                                          onTap: () => context.go(AppRoutes.login),
                                          child: const Text(
                                            'Giriş Yap',
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

 class ForgotPasswordScreen extends ConsumerStatefulWidget {
   const ForgotPasswordScreen({super.key});
   @override
   ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
 }

// Profile Screen
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: NotebookAppBar(
        title: 'Profil',
        showBackButton: true,
        centerTitle: false,
        foregroundColor: const Color(0xFF706A5F),
        onBackPressed: () {
          context.go(AppRoutes.home);
        },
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
                painter: _ProfileRuledPaperPainter(),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingLG),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    // Profile Card
                    NotebookCard(
                      borderColor: const Color(0xFF4B4439),
                      borderWidth: 2,
                      borderBottomExtraWidth: 1.5,
                      backgroundColor: const Color(0xFFFEF9F2),
                      elevation: 0,
                      padding: const EdgeInsets.all(AppDimensions.paddingLG),
                      child: Column(
                        children: [
                          // User Icon
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(40),
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 40,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.paddingLG),
                          // Welcome Text
                          Text(
                            'Hoş Geldiniz!',
                            style: AppTypography.h4.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.foreground,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.paddingMD),
                          // User Email
                          authState.when(
                            data: (user) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.paddingMD,
                                vertical: AppDimensions.paddingSM,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.success.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: AppColors.success,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Giriş yapıldı: ${user?.email ?? "Bilinmeyen"}',
                                    style: TextStyle(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            loading: () => const CircularProgressIndicator(),
                            error: (_, __) => const Text('Hata oluştu'),
                          ),
                          const SizedBox(height: AppDimensions.paddingLG),
                          // Logout Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton(
                              onPressed: () async {
                                final authService = ref.read(authServiceProvider);
                                await authService.signOut();
                                if (context.mounted) {
                                  context.go(AppRoutes.login);
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.red.shade50,
                                side: BorderSide(color: Colors.red.shade300, width: 2.0),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.logout,
                                    color: Colors.red.shade700,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Çıkış Yap',
                                    style: TextStyle(
                                      color: Colors.red.shade700,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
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
}

class _ProfileRuledPaperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgLinePaint = Paint()
      ..color = const Color(0xFFE6DACC).withOpacity(0.6)
      ..strokeWidth = 1.0;

    // Horizontal lines every 24 px
    const spacing = 24.0;
    for (double y = 8; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), bgLinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
   final _formKey = GlobalKey<FormState>();
   final _emailController = TextEditingController();

   @override
   void dispose() {
     _emailController.dispose();
     super.dispose();
   }

   Future<void> _onSubmit() async {
     if (!_formKey.currentState!.validate()) return;
     
     ref.read(isLoadingProvider.notifier).state = true;
     ref.read(errorMessageProvider.notifier).state = null;
     
     try {
       final authService = ref.read(authServiceProvider);
       await authService.resetPassword(_emailController.text.trim());
       
       if (!mounted) return;
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(
           content: Text('Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.'),
           backgroundColor: Colors.green,
         ),
       );
       context.go(AppRoutes.login);
     } catch (e) {
       ref.read(errorMessageProvider.notifier).state = 'Bir hata oluştu: $e';
     } finally {
       ref.read(isLoadingProvider.notifier).state = false;
     }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isLoadingProvider);
    final errorMessage = ref.watch(errorMessageProvider);
    
    return Scaffold(
       backgroundColor: AppColors.surface,
       appBar: const NotebookAppBar(
         title: 'Notebook Finance',
         showBackButton: true,
         centerTitle: false,
         foregroundColor: Color(0xFF706A5F),
       ),
       body: SizedBox.expand(
         child: Stack(
           children: [
             Positioned.fill(
               child: Container(
                 decoration: const BoxDecoration(
                   gradient: LinearGradient(
                     begin: Alignment.topCenter,
                     end: Alignment.bottomCenter,
                     colors: AppColors.backgroundGradient,
                   ),
                 ),
               ),
             ),
             Positioned.fill(child: CustomPaint(painter: _LoginRuledPaperPainter())),
             SafeArea(
               top: false,
               bottom: false,
               child: Padding(
                 padding: const EdgeInsets.all(AppDimensions.paddingLG),
                 child: Builder(
                   builder: (context) {
                     final screenHeight = MediaQuery.of(context).size.height;
                     final topPad = MediaQuery.of(context).padding.top;
                     final bottomPad = MediaQuery.of(context).padding.bottom;
                     const appBarHeight = kToolbarHeight;
                     final minContentHeight = screenHeight - topPad - bottomPad - appBarHeight;

                     return ConstrainedBox(
                       constraints: BoxConstraints(minHeight: minContentHeight),
                       child: Center(
                         child: ConstrainedBox(
                           constraints: const BoxConstraints(maxWidth: 520),
                           child: NotebookCard(
                             borderColor: const Color(0xFF4B4439),
                             borderWidth: 2,
                             borderBottomExtraWidth: 1.5,
                             backgroundColor: const Color(0xFFFEF9F2),
                             elevation: 0,
                             margin: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
                             padding: const EdgeInsets.all(AppDimensions.paddingLG),
                             child: Form(
                               key: _formKey,
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.stretch,
                                 mainAxisSize: MainAxisSize.min,
                                 children: [
                                   Text(
                                     'Şifremi Unuttum',
                                     style: AppTypography.h5.copyWith(
                                       fontWeight: FontWeight.w700,
                                       color: AppColors.foreground,
                                     ),
                                   ),
                                   const SizedBox(height: AppDimensions.paddingMD),
                                   Text(
                                     'E-posta adresinizi girin, size şifre sıfırlama bağlantısı gönderelim.',
                                     style: AppTypography.bodyMedium.copyWith(
                                       color: AppColors.foreground.withOpacity(0.7),
                                     ),
                                   ),
                                   const SizedBox(height: AppDimensions.paddingLG),
                                   NotebookTextField(
                                     label: 'E-posta',
                                     hint: 'you@example.com',
                                     controller: _emailController,
                                     keyboardType: TextInputType.emailAddress,
                                     validator: (v) {
                                       if (v == null || v.isEmpty) return 'E-posta gerekli';
                                       if (!v.contains('@')) return 'Geçerli bir e-posta girin';
                                       return null;
                                     },
                                   ),
                                   if (errorMessage != null) ...[
                                     const SizedBox(height: AppDimensions.paddingMD),
                                     Container(
                                       padding: const EdgeInsets.all(AppDimensions.paddingMD),
                                       decoration: BoxDecoration(
                                         color: Colors.red.shade50,
                                         border: Border.all(color: Colors.red.shade200),
                                         borderRadius: BorderRadius.circular(8),
                                       ),
                                       child: Text(
                                         errorMessage,
                                         style: TextStyle(
                                           color: Colors.red.shade700,
                                           fontSize: 14,
                                         ),
                                       ),
                                     ),
                                   ],
                                   const SizedBox(height: AppDimensions.paddingLG),
                                   SizedBox(
                                     height: 48,
                                     child: OutlinedButton(
                                       onPressed: isLoading ? null : _onSubmit,
                                       style: OutlinedButton.styleFrom(
                                         backgroundColor: const Color(0xFFFFF9F2),
                                         side: const BorderSide(color: Color(0xFF4B4439), width: 2.0),
                                         shape: RoundedRectangleBorder(
                                           borderRadius: BorderRadius.circular(24),
                                         ),
                                         padding: const EdgeInsets.symmetric(horizontal: 16),
                                       ),
                                       child: isLoading
                                           ? const SizedBox(
                                               width: 20,
                                               height: 20,
                                               child: CircularProgressIndicator(
                                                 strokeWidth: 2,
                                                 valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A1A1A)),
                                               ),
                                             )
                                           : const Text(
                                               'Şifre Sıfırlama Bağlantısı Gönder',
                                               style: TextStyle(
                                                 color: Color(0xFF1A1A1A),
                                                 fontSize: 16,
                                                 fontWeight: FontWeight.w800,
                                               ),
                                             ),
                                     ),
                                   ),
                                   const SizedBox(height: AppDimensions.paddingMD),
                                   Center(
                                     child: GestureDetector(
                                       onTap: () => context.go(AppRoutes.login),
                                       child: const Text(
                                         'Giriş ekranına dön',
                                         style: TextStyle(
                                           color: AppColors.primary,
                                           fontWeight: FontWeight.w700,
                                         ),
                                       ),
                                     ),
                                   ),
                                 ],
                               ),
                             ),
                           ),
                         ),
                       ),
                     );
                   },
                 ),
               ),
             ),
           ],
         ),
       ),
     );
   }
 }

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Home')));
}

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Add Expense')));
}

class EditExpenseScreen extends StatelessWidget {
  final String expenseId;
  const EditExpenseScreen({super.key, required this.expenseId});
  @override
  Widget build(BuildContext context) {
    return AddExpensePage(expenseId: expenseId);
  }
}

// ExpenseDetailScreen placeholder'ı kaldırıldı - gerçek sayfa import edildi

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Categories')));
}

class AddCategoryScreen extends StatelessWidget {
  const AddCategoryScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Add Category')));
}

class EditCategoryScreen extends StatelessWidget {
  final String categoryId;
  const EditCategoryScreen({super.key, required this.categoryId});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Edit Category: $categoryId')));
}

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Budget')));
}

class AddBudgetScreen extends StatelessWidget {
  const AddBudgetScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Add Budget')));
}

class EditBudgetScreen extends StatelessWidget {
  final String budgetId;
  const EditBudgetScreen({super.key, required this.budgetId});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Edit Budget: $budgetId')));
}

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Analytics')));
}

class MonthlyReportScreen extends StatelessWidget {
  const MonthlyReportScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Monthly Report')));
}

class YearlyReportScreen extends StatelessWidget {
  const YearlyReportScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Yearly Report')));
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Settings')));
}


class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('About')));
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Privacy')));
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Terms')));
}

// New Budget Planning Screens
class BudgetPlanningScreen extends ConsumerStatefulWidget {
  const BudgetPlanningScreen({super.key});

  @override
  ConsumerState<BudgetPlanningScreen> createState() => _BudgetPlanningScreenState();
}

class _BudgetPlanningScreenState extends ConsumerState<BudgetPlanningScreen> {
  String _selectedCategory = 'food';
  String _selectedResetCycle = 'monthly';
  String _selectedAlertThreshold = '70%';
  int? get _selectedAlertThresholdInt {
    final onlyDigits = _selectedAlertThreshold.replaceAll('%', '').trim();
    final parsed = int.tryParse(onlyDigits);
    if (parsed == null) return null;
    return parsed.clamp(1, 100);
  }
  bool _showAllCategories = false;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _customCategoryController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  bool _didInitFromExtra = false;

  @override
  void dispose() {
    _amountController.dispose();
    _customCategoryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Extra'dan düzenlenecek bütçeyi al ve formu bir kez doldur
    final extraObj = GoRouterState.of(context).extra;
    final CategoryBudget? incoming = extraObj is CategoryBudget ? extraObj : null;
    if (incoming != null && !_didInitFromExtra) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _selectedCategory = incoming.categoryId;
          _selectedResetCycle = incoming.resetCycle;
          _selectedAlertThreshold = incoming.alertThresholdPercent != null
              ? '${incoming.alertThresholdPercent}%'
              : _selectedAlertThreshold;
          _amountController.text = incoming.budgetAmount.toStringAsFixed(0);
          _customCategoryController.text = incoming.customCategoryName ?? '';
          _notesController.text = incoming.notes ?? '';
          _startDate = incoming.startDate;
          _endDate = incoming.endDate;
          _didInitFromExtra = true;
        });
      });
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: NotebookAppBar(
        title: (incoming != null) ? 'Edit Budget' : 'New Budget',
        showBackButton: false,
        centerTitle: true,
        foregroundColor: const Color(0xFF4B4439),
        backgroundColor: const Color(0xFFFFF1E3),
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
                children: [
                  // Budget Details Card
                  _buildBudgetDetailsCard(),
                  const SizedBox(height: 16),
                  // Smart Suggestions Card
                  _buildSmartSuggestionsCard(),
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
                  context.go(AppRoutes.home);
                  break;
                case 1:
                  // Add -> Add Expense sayfasına yönlendir
                  context.go(AppRoutes.addExpense);
                  break;
                case 2:
                  // Budget - zaten bu sayfadayız
                  break;
                case 3:
                  // Analytics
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
            items: [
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

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Text(
        'Hedefler\n(Yakında gelecek)',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18),
      ),
    ),
  );
}

class RecurringExpensesScreen extends StatelessWidget {
  const RecurringExpensesScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Text(
        'Tekrarlanan Harcamalar\n(Yakında gelecek)',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18),
      ),
    ),
  );
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Text(
        'Raporlar\n(Yakında gelecek)',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 18),
      ),
    ),
  );
}

// Budget Details Card Methods
extension BudgetPlanningMethods on _BudgetPlanningScreenState {
  Widget _buildBudgetDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4B4439), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Row(
            children: [
              Icon(Icons.list_alt, size: 18, color: Color(0xFF4B4439)),
              SizedBox(width: 8),
              Text(
                'Budget Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B4439),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Category Section
          _buildCategorySection(),
          const SizedBox(height: 20),
          
          // Amount Section
          _buildAmountSection(),
          const SizedBox(height: 20),
          
          // Reset Cycle Section
          _buildResetCycleSection(),
          const SizedBox(height: 20),
          
          // Start & End Section
          _buildStartEndSection(),
          const SizedBox(height: 20),
          
          // Alert Threshold Section
          _buildAlertThresholdSection(),
          const SizedBox(height: 20),
          
          // Notes Section
          _buildNotesSection(),
          const SizedBox(height: 24),
          
          // Create/Save Button
          _buildCreateBudgetButton(),
          const SizedBox(height: 10),
          // Delete Button (only in edit mode)
          _buildDeleteBudgetButton(),
        ],
      ),
    );
  }

  String _getCycleDisplayName(String cycle) {
    switch (cycle) {
      case 'daily':
        return 'Daily';
      case 'weekly':
        return 'Weekly';
      case 'monthly':
        return 'Monthly';
      case 'yearly':
        return 'Yearly';
      case 'custom':
        return 'Custom';
      default:
        return 'Monthly';
    }
  }

  Widget _buildCategorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header with expand button
        Row(
          children: [
            const Text(
              'Category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4B4439),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                setState(() {
                  _showAllCategories = !_showAllCategories;
                });
              },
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
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    size: 18,
                    color: Color(0xFF4B4439),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Compact view (2x2 grid)
        AnimatedSize(
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
          child: _showAllCategories ? _buildAllCategories() : _buildCompactCategories(),
        ),
      ],
    );
  }

  Widget _buildCompactCategories() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildCategoryButton('food', 'Food', Icons.restaurant)),
            const SizedBox(width: 8),
            Expanded(child: _buildCategoryButton('transport', 'Transport', Icons.directions_bus)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildCategoryButton('shopping', 'Shopping', Icons.shopping_bag)),
            const SizedBox(width: 8),
            Expanded(child: _buildCategoryButton('education', 'Education', Icons.school)),
          ],
        ),
        const SizedBox(height: 12),
        // Custom category input removed per request
      ],
    );
  }

  Widget _buildAllCategories() {
    final allCategories = [
      {'id': 'food', 'name': 'Food', 'icon': Icons.restaurant},
      {'id': 'transport', 'name': 'Transport', 'icon': Icons.directions_bus},
      {'id': 'shopping', 'name': 'Shopping', 'icon': Icons.shopping_bag},
      {'id': 'education', 'name': 'Education', 'icon': Icons.school},
      {'id': 'entertainment', 'name': 'Entertainment', 'icon': Icons.movie},
      {'id': 'health', 'name': 'Health', 'icon': Icons.local_hospital},
      {'id': 'bills', 'name': 'Bills', 'icon': Icons.receipt},
      {'id': 'other', 'name': 'Other', 'icon': Icons.category},
    ];

    return Column(
      children: [
        // Grid layout for all categories
        ...List.generate(
          (allCategories.length / 2).ceil(),
          (rowIndex) {
            final startIndex = rowIndex * 2;
            final endIndex = (startIndex + 2).clamp(0, allCategories.length);
            final rowCategories = allCategories.sublist(startIndex, endIndex);
            
            return Padding(
              padding: EdgeInsets.only(bottom: rowIndex < (allCategories.length / 2).ceil() - 1 ? 8 : 0),
              child: Row(
                children: [
                  ...rowCategories.map((category) => 
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: rowCategories.indexOf(category) == 0 && rowCategories.length == 2 ? 8 : 0,
                        ),
                        child: _buildCategoryButton(
                          category['id'] as String,
                          category['name'] as String,
                          category['icon'] as IconData,
                        ),
                      ),
                    ),
                  ),
                  // Fill empty space if odd number of categories
                  if (rowCategories.length == 1)
                    const Expanded(child: SizedBox()),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const Text(
          'Pick a category or add a custom one below',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryButton(String category, String label, IconData icon) {
    final isSelected = _selectedCategory == category;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4B4439) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF4B4439),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                key: ValueKey('${category}_icon'),
                size: 16,
                color: isSelected ? Colors.white : const Color(0xFF4B4439),
              ),
            ),
            const SizedBox(width: 6),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF4B4439),
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Amount',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B4439),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: '\$ 0.00',
                  hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
                  filled: true,
                  fillColor: const Color(0xFFFAF9F7),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: const Color(0xFF4B4439).withOpacity(0.3)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: const Color(0xFF4B4439).withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFF4B4439), width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF4B4439), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Color(0xFF4B4439)),
                  const SizedBox(width: 6),
                  Text(
                    _getCycleDisplayName(_selectedResetCycle),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF4B4439),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Set how much you plan to spend',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }

  Widget _buildResetCycleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Reset Cycle',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B4439),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildCycleButton('monthly', 'Monthly')),
            const SizedBox(width: 8),
            Expanded(child: _buildCycleButton('weekly', 'Weekly')),
            const SizedBox(width: 8),
            Expanded(child: _buildCycleButton('custom', 'Custom')),
          ],
        ),
      ],
    );
  }

  Widget _buildCycleButton(String cycle, String label) {
    final isSelected = _selectedResetCycle == cycle;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedResetCycle = cycle;
          _applyCycleDates();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4B4439) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF4B4439),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF4B4439),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStartEndSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Start & End',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B4439),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDateButton('Start', _startDate, () {
                if (_selectedResetCycle == 'custom') {
                  _selectStartDate();
                } else {
                  // Otomatik aralıklarda manuel seçim yok
                }
              }),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildDateButton('End', _endDate, () {
                if (_selectedResetCycle == 'custom') {
                  _selectEndDate();
                } else {
                  // Otomatik aralıklarda manuel seçim yok
                }
              }),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateButton(String label, DateTime date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF4B4439), width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 16, color: Color(0xFF4B4439)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$label: ${date.day}/${date.month}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4B4439),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: _getFirstDateBoundary(),
      lastDate: _getLastDateBoundary(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4B4439),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF4B4439),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
        _applyCycleDates(fromStartChange: true);
      });
    }
  }

  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _getFirstDateBoundary(isEnd: true),
      lastDate: _getLastDateBoundary(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4B4439),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF4B4439),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  DateTime _getFirstDateBoundary({bool isEnd = false}) {
    final now = DateTime.now();
    switch (_selectedResetCycle) {
      case 'weekly':
        final startOfWeek = _startDate;
        return isEnd ? startOfWeek.add(const Duration(days: 1)) : startOfWeek;
      case 'monthly':
        final firstDay = DateTime(_startDate.year, _startDate.month, 1);
        return isEnd ? _startDate.add(const Duration(days: 1)) : firstDay;
      case 'custom':
      default:
        return isEnd ? _startDate.add(const Duration(days: 1)) : DateTime(now.year - 5);
    }
  }

  DateTime _getLastDateBoundary() {
    switch (_selectedResetCycle) {
      case 'weekly':
        return _startDate.add(const Duration(days: 6));
      case 'monthly':
        final lastDay = DateTime(_startDate.year, _startDate.month + 1, 0);
        return lastDay;
      case 'custom':
      default:
        return DateTime(_startDate.year + 5);
    }
  }

  void _applyCycleDates({bool fromStartChange = false}) {
    // Döngüye göre start/end otomatik ayarla. Custom'da sadece sınırları güncelle.
    if (_selectedResetCycle == 'weekly') {
      // Haftalık: start haftanın başlangıcı gibi; end = start + 6
      final start = fromStartChange ? _startDate : DateTime.now();
      final normalizedStart = DateTime(start.year, start.month, start.day);
      _startDate = normalizedStart;
      _endDate = normalizedStart.add(const Duration(days: 6));
    } else if (_selectedResetCycle == 'monthly') {
      // Aylık: start = ayın 1'i, end = ayın son günü
      final base = fromStartChange ? _startDate : DateTime.now();
      final firstDay = DateTime(base.year, base.month, 1);
      final lastDay = DateTime(base.year, base.month + 1, 0);
      _startDate = firstDay;
      _endDate = lastDay;
    } else {
      // Custom: mevcut değerleri koru, sadece geçerlilik sınırları değişir
      if (fromStartChange && !_endDate.isAfter(_startDate)) {
        _endDate = _startDate.add(const Duration(days: 1));
      }
    }
  }

  Widget _buildAlertThresholdSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Alert Threshold',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B4439),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildThresholdButton('70%')),
            const SizedBox(width: 8),
            Expanded(child: _buildThresholdButton('80%')),
            const SizedBox(width: 8),
            Expanded(child: _buildThresholdButton('90%')),
            const SizedBox(width: 8),
            Expanded(child: _buildThresholdButton('Off')),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Get notified when you are close to your limit',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }

  Widget _buildThresholdButton(String threshold) {
    final isSelected = _selectedAlertThreshold == threshold;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAlertThreshold = threshold;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4B4439) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF4B4439),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            threshold,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : const Color(0xFF4B4439),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Notes (optional)',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B4439),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Add a doodle or memo...',
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
            filled: true,
            fillColor: const Color(0xFFFAF9F7),
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: const Color(0xFF4B4439).withOpacity(0.3)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: const Color(0xFF4B4439).withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF4B4439), width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSmartSuggestionsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4B4439), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Row(
            children: [
              Icon(Icons.lightbulb_outline, size: 18, color: Color(0xFF4B4439)),
              SizedBox(width: 8),
              Text(
                'Smart Suggestions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4B4439),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Suggestion 1
          _buildSuggestionItem(
            icon: Icons.trending_down,
            title: 'Based on last month',
            description: 'You spent \$1,200 on Food last month',
            action: 'Use \$1,000',
            onTap: () {
              _amountController.text = '1000';
            },
          ),
          const SizedBox(height: 12),
          
          // Suggestion 2
          _buildSuggestionItem(
            icon: Icons.savings,
            title: 'Stay under \$1,000',
            description: 'This will help you save 20% more',
            action: 'Apply',
            onTap: () {
              _amountController.text = '1000';
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionItem({
    required IconData icon,
    required String title,
    required String description,
    required String action,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF9F7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF4B4439).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF4B4439)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4B4439),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF4B4439),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                action,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateBudgetButton() {
    final extraObj = GoRouterState.of(context).extra;
    final bool isEditing = extraObj is CategoryBudget;
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: ElevatedButton(
        onPressed: _createBudget,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4B4439),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFF4B4439), width: 1.5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isEditing ? Icons.check_circle_outline : Icons.add_circle_outline, size: 18),
            const SizedBox(width: 8),
            Text(
              isEditing ? 'Save Changes' : 'Create Budget',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeleteBudgetButton() {
    final extraObj = GoRouterState.of(context).extra;
    final CategoryBudget? incoming = extraObj is CategoryBudget ? extraObj : null;
    if (incoming == null) return const SizedBox.shrink();
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: OutlinedButton(
        onPressed: () => _deleteBudget(incoming),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFB00020),
          side: const BorderSide(color: Color(0xFFB00020), width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        ),
        child: const Text('Delete Budget'),
      ),
    );
  }

  Future<void> _createBudget() async {
    if (_amountController.text.isEmpty) {
      _showSnackBar('Lütfen bir tutar girin');
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showSnackBar('Geçerli bir tutar girin');
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      _showSnackBar('Oturum açık değil');
      return;
    }

    final now = DateTime.now();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4B4439)),
        ),
      ),
    );

    try {
      final extraObj = GoRouterState.of(context).extra;
      final CategoryBudget? incoming = extraObj is CategoryBudget ? extraObj : null;
      if (incoming != null) {
        // Update existing budget
        final updateUseCase = ref.read(updateCategoryBudgetUseCaseProvider);
        await updateUseCase(incoming.copyWith(
          categoryId: _selectedCategory,
          budgetAmount: amount,
          resetCycle: _selectedResetCycle,
          startDate: _startDate,
          endDate: _endDate,
          alertThresholdPercent: _selectedAlertThresholdInt,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          customCategoryName: _selectedCategory == 'custom' && _customCategoryController.text.trim().isNotEmpty
              ? _customCategoryController.text.trim()
              : null,
        ));
      } else {
        // Create new budget
        final addCategoryBudget = ref.read(addCategoryBudgetUseCaseProvider);
        await addCategoryBudget(
          categoryId: _selectedCategory,
          year: now.year,
          month: now.month,
          budgetAmount: amount,
          currency: 'USD',
          userId: user.uid,
          resetCycle: _selectedResetCycle,
          startDate: _startDate,
          endDate: _endDate,
          alertThresholdPercent: _selectedAlertThresholdInt,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          customCategoryName: _selectedCategory == 'custom' && _customCategoryController.text.trim().isNotEmpty
              ? _customCategoryController.text.trim()
              : null,
        );
      }

      ref.invalidate(currentMonthCategoryBudgetsProvider);
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFF4B4439), width: 2),
            ),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 24),
                SizedBox(width: 8),
                Text(
                  'Bütçe kaydedildi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B4439),
                  ),
                ),
              ],
            ),
            content: Text(
              '${_getCategoryName(_selectedCategory)} için \$${amount.toStringAsFixed(0)} bütçe kaydedildi.',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFF4B4439),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: const Text('Tamam'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _showSnackBar(e.toString());
    }
  }

  Future<void> _deleteBudget(CategoryBudget budget) async {
    final confirmed = await showDialog<bool>(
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
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sil')),
        ],
      ),
    );
    if (confirmed != true) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4B4439)),
        ),
      ),
    );

    try {
      final deleteUseCase = ref.read(deleteCategoryBudgetUseCaseProvider);
      await deleteUseCase(budget.id);
      ref.invalidate(currentMonthCategoryBudgetsProvider);
      if (mounted) Navigator.of(context).pop();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _showSnackBar(e.toString());
    }
  }

  String _getCategoryName(String category) {
    switch (category) {
      case 'food':
        return 'Food';
      case 'transport':
        return 'Transport';
      case 'shopping':
        return 'Shopping';
      case 'education':
        return 'Education';
      default:
        return _customCategoryController.text.isNotEmpty 
            ? _customCategoryController.text 
            : 'Custom';
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF4B4439),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
