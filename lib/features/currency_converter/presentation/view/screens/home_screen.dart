import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../../../shared/widgets/custom_loading.dart';
import '../../../../../shared/widgets/custom_material_button.dart';
import '../../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../../authentication/presentation/bloc/auth_event.dart';
import '../../../../authentication/presentation/bloc/auth_state.dart';
import '../../../../authentication/presentation/view/screens/login_screen.dart';
import '../../../data/models/currency_model.dart';
import '../../bloc/currency_bloc.dart';
import '../../bloc/currency_event.dart';
import '../../bloc/currency_state.dart';
import '../widgets/amount_input_field.dart';
import '../widgets/conversion_result_card.dart';
import '../widgets/currency_chip.dart';
import '../widgets/currency_picker.dart';
import '../widgets/recent_conversions.dart';
import '../widgets/trend_button.dart';
import 'trend_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();

    // Initialize currency data
    context.read<CurrencyBloc>().add(const CurrencyInitialized());
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showCurrencyPicker({
    required String title,
    required List<CurrencyModel> currencies,
    required CurrencyModel? selectedCurrency,
    required Function(CurrencyModel) onCurrencySelected,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CurrencyPicker(
        currencies: currencies,
        selectedCurrency: selectedCurrency,
        title: title,
        onCurrencySelected: onCurrencySelected,
      ),
    );
  }

  void _handleConvert() {
    final state = context.read<CurrencyBloc>().state;
    if (state is CurrencyLoaded) {
      if (state.fromCurrency != null && state.toCurrency != null) {
        context.read<CurrencyBloc>().add(
          CurrencyConvertRequested(
            from: state.fromCurrency!.code,
            to: state.toCurrency!.code,
            amount: state.amount,
          ),
        );
      }
    }
  }

  void _handleSwap() {
    context.read<CurrencyBloc>().add(const CurrencySwapRequested());
  }

  void _handleTrendView() {
    final state = context.read<CurrencyBloc>().state;
    String? fromCurrency;
    String? toCurrency;

    // Get currency codes from current state
    if (state is CurrencyLoaded) {
      fromCurrency = state.fromCurrency?.code;
      toCurrency = state.toCurrency?.code;
    } else if (state is CurrencyTrendLoaded) {
      fromCurrency = state.fromCurrency?.code;
      toCurrency = state.toCurrency?.code;
    }

    if (fromCurrency != null && toCurrency != null) {
      // Always load fresh trend data
      context.read<CurrencyBloc>().add(
        CurrencyTrendRequested(from: fromCurrency, to: toCurrency),
      );

      // Wait a bit for the data to load, then show bottom sheet
      Future.delayed(const Duration(milliseconds: 500), () {
        if (context.mounted) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: BlocProvider.value(
                value: context.read<CurrencyBloc>(),
                child: TrendScreen(
                  fromCurrency: fromCurrency!,
                  toCurrency: toCurrency!,
                  isBottomSheet: true,
                ),
              ),
            ),
          );
        }
      });
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.logout, color: Color(0xFF7C3AED), size: 24),
              SizedBox(width: 12),
              Text(
                'Logout',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout? You will need to sign in again to access your account.',
            style: TextStyle(fontSize: 16, color: Color(0xFF64748B)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.read<AuthBloc>().add(const AuthSignOutRequested());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(
            'Currency Converter',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : const Color(0xFF1E293B))
                    .withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.logout,
                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                ),
                onPressed: () => _showLogoutDialog(context),
              ),
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? AppTheme.darkBackgroundGradient
                : AppTheme.lightBackgroundGradient,
          ),
          child: BlocBuilder<CurrencyBloc, CurrencyState>(
            builder: (context, state) {
              if (state is CurrencyLoading) {
                return const CustomLoading(message: 'Loading currencies...');
              }

              if (state is CurrencyError) {
                return _buildErrorState(state);
              }

              if (state is CurrencyLoaded) {
                return _buildLoadedState(state);
              }

              if (state is CurrencyTrendLoaded) {
                return _buildLoadedState(
                  CurrencyLoaded(
                    currencies: state.currencies,
                    fromCurrency: state.fromCurrency,
                    toCurrency: state.toCurrency,
                    amount: state.amount,
                    conversion: state.conversion,
                    recentConversions: state.recentConversions,
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(CurrencyError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const Gap(16),
            Text(
              'Something went wrong',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Gap(8),
            Text(
              state.message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(24),
            CustomMaterialButton(
              text: 'Try Again',
              onPressed: () {
                context.read<CurrencyBloc>().add(const CurrencyInitialized());
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedState(CurrencyLoaded state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + kToolbarHeight + 12,
            left: 16,
            right: 16,
            bottom: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppTheme.lightPrimaryGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryPurple.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back!',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Gap(8),
                    Text(
                      'Convert currencies with real-time rates',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0),

              const Gap(16),

              // Currency selection
              Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.2 : 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Currency Selection',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const Gap(12),
                        Row(
                          children: [
                            Expanded(
                              child: CurrencyChip(
                                currency: state.fromCurrency,
                                label: 'From',
                                onTap: () => _showCurrencyPicker(
                                  title: 'Select From Currency',
                                  currencies: state.currencies,
                                  selectedCurrency: state.fromCurrency,
                                  onCurrencySelected: (currency) {
                                    context.read<CurrencyBloc>().add(
                                      CurrencyFromChanged(currency: currency),
                                    );
                                  },
                                ),
                              ),
                            ),

                            const Gap(10),

                            // Swap button
                            GestureDetector(
                              onTap: _handleSwap,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.lightPrimaryGradient,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryPurple.withOpacity(
                                        0.2,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.swap_horiz,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ).animate().scale(duration: 300.ms),

                            const Gap(12),

                            Expanded(
                              child: CurrencyChip(
                                currency: state.toCurrency,
                                label: 'To',
                                onTap: () => _showCurrencyPicker(
                                  title: 'Select To Currency',
                                  currencies: state.currencies,
                                  selectedCurrency: state.toCurrency,
                                  onCurrencySelected: (currency) {
                                    context.read<CurrencyBloc>().add(
                                      CurrencyToChanged(currency: currency),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 200.ms)
                  .slideY(begin: 0.2, end: 0),

              const Gap(16),

              // Amount input
              Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isDark ? 0.2 : 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: AmountInputField(
                      amount: state.amount,
                      onAmountChanged: (amount) {
                        context.read<CurrencyBloc>().add(
                          CurrencyAmountChanged(amount: amount),
                        );
                      },
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 400.ms)
                  .slideY(begin: 0.2, end: 0),

              const Gap(16),

              // Convert button
              Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.lightPrimaryGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryPurple.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: CustomMaterialButton(
                      text: 'Convert Currency',
                      onPressed: state.isConverting ? null : _handleConvert,
                      isLoading: state.isConverting,
                      backgroundColor: Colors.transparent,
                      textColor: Colors.white,
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 600.ms)
                  .slideY(begin: 0.2, end: 0),

              const Gap(16),

              // Conversion result
              if (state.conversion != null &&
                  state.fromCurrency != null &&
                  state.toCurrency != null)
                ConversionResultCard(
                      conversion: state.conversion!,
                      fromCurrency: state.fromCurrency!,
                      toCurrency: state.toCurrency!,
                      onSwap: _handleSwap,
                    )
                    .animate()
                    .fadeIn(duration: 800.ms, delay: 800.ms)
                    .slideY(begin: 0.3, end: 0),

              const Gap(16),

              // Trend button
              if (state.fromCurrency != null && state.toCurrency != null)
                TrendButton(
                      fromCurrency: state.fromCurrency!,
                      toCurrency: state.toCurrency!,
                      onPressed: _handleTrendView,
                    )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 1000.ms)
                    .slideY(begin: 0.2, end: 0),

              const Gap(16),

              // Recent conversions
              if (state.recentConversions.isNotEmpty)
                RecentConversions(
                      conversions: state.recentConversions,
                      onConversionSelected: (conversion) {
                        // TODO: Handle recent conversion selection
                      },
                    )
                    .animate()
                    .fadeIn(duration: 600.ms, delay: 1200.ms)
                    .slideY(begin: 0.2, end: 0),
            ],
          ),
        ),
      ),
    );
  }
}
