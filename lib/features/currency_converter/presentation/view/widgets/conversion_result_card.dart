import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/app_theme.dart';
import '../../../data/models/conversion_model.dart';
import '../../../data/models/currency_model.dart';

class ConversionResultCard extends StatefulWidget {
  final ConversionModel conversion;
  final CurrencyModel fromCurrency;
  final CurrencyModel toCurrency;
  final VoidCallback? onSwap;

  const ConversionResultCard({
    super.key,
    required this.conversion,
    required this.fromCurrency,
    required this.toCurrency,
    this.onSwap,
  });

  @override
  State<ConversionResultCard> createState() => _ConversionResultCardState();
}

class _ConversionResultCardState extends State<ConversionResultCard>
    with TickerProviderStateMixin {
  late AnimationController _countUpController;
  late AnimationController _fadeController;
  late Animation<double> _countUpAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _countUpController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _countUpAnimation =
        Tween<double>(
          begin: 0.0,
          end:
              widget.conversion.result.conversions[widget.toCurrency.code] ??
              0.0,
        ).animate(
          CurvedAnimation(
            parent: _countUpController,
            curve: Curves.easeOutCubic,
          ),
        );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    // Start animations
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _countUpController.forward();
    });
  }

  @override
  void dispose() {
    _countUpController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryPurple.withOpacity(0.1),
              AppTheme.secondaryPurple.withOpacity(0.1),
              AppTheme.accentPink.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryPurple.withOpacity(0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryPurple.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header with enhanced design
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: AppTheme.lightPrimaryGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.currency_exchange,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const Gap(8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Conversion Result',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryPurple,
                                  ),
                            ),
                            Text(
                              'Real-time exchange rate',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface.withOpacity(0.6),
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (widget.onSwap != null)
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primaryPurple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          onPressed: widget.onSwap,
                          icon: Icon(
                            Icons.swap_horiz,
                            color: AppTheme.primaryPurple,
                          ),
                        ),
                      ),
                  ],
                ),

                const Gap(16),

                // From amount with enhanced design
                _AmountRow(
                  currency: widget.fromCurrency,
                  amount: double.parse(widget.conversion.amount),
                  isFrom: true,
                ),

                const Gap(16),

                // Enhanced arrow with animation
                Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppTheme.lightPrimaryGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primaryPurple.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_downward_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    )
                    .animate()
                    .scale(duration: 800.ms)
                    .then()
                    .shimmer(duration: 1000.ms),

                const Gap(16),

                // To amount with count-up animation and enhanced design
                AnimatedBuilder(
                  animation: _countUpAnimation,
                  builder: (context, child) {
                    return _AmountRow(
                      currency: widget.toCurrency,
                      amount: _countUpAnimation.value,
                      isFrom: false,
                    );
                  },
                ),

                const Gap(16),

                // Enhanced rate info
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        isDark ? const Color(0xFF334155) : Colors.white,
                        isDark
                            ? const Color(0xFF475569)
                            : const Color(0xFFF8FAFC),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryPurple.withOpacity(0.1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.trending_up,
                                color: AppTheme.successGreen,
                                size: 20,
                              ),
                              const Gap(8),
                              Text(
                                'Exchange Rate',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface.withOpacity(0.8),
                                    ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Live',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AppTheme.successGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const Gap(8),
                      Text(
                        '1 ${widget.fromCurrency.code} = ${widget.conversion.result.rate.toStringAsFixed(4)} ${widget.toCurrency.code}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryPurple,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Gap(8),
                      Text(
                        'Last updated: ${DateTime.now().toString().substring(11, 19)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.5),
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
    ).animate().slideY(
      begin: 0.3,
      end: 0,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
    );
  }
}

class _AmountRow extends StatelessWidget {
  final CurrencyModel currency;
  final double amount;
  final bool isFrom;

  const _AmountRow({
    required this.currency,
    required this.amount,
    required this.isFrom,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: isFrom
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  isDark ? const Color(0xFF334155) : Colors.white,
                  isDark ? const Color(0xFF475569) : const Color(0xFFF8FAFC),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryPurple.withOpacity(0.1),
                  AppTheme.secondaryPurple.withOpacity(0.1),
                ],
              ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isFrom
              ? Theme.of(context).colorScheme.outline.withOpacity(0.2)
              : AppTheme.primaryPurple.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: isFrom
                ? Colors.black.withOpacity(isDark ? 0.2 : 0.05)
                : AppTheme.primaryPurple.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Enhanced Flag
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: isFrom ? null : AppTheme.lightPrimaryGradient,
              color: isFrom ? AppTheme.primaryPurple.withOpacity(0.1) : null,
              borderRadius: BorderRadius.circular(12),
              boxShadow: isFrom
                  ? null
                  : [
                      BoxShadow(
                        color: AppTheme.primaryPurple.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Center(
              child: Text(
                currency.flag,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isFrom ? AppTheme.primaryPurple : Colors.white,
                ),
              ),
            ),
          ),

          const Gap(16),

          // Amount and currency info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currency.code,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isFrom
                        ? Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.8)
                        : AppTheme.primaryPurple,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(6),
                Text(
                  currency.name,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.6),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),

          const Gap(8),

          // Enhanced Amount
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${currency.symbol}${_formatAmount(amount)}',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isFrom
                        ? Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.8)
                        : AppTheme.primaryPurple,
                    fontSize: 24,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                if (!isFrom) ...[
                  const Gap(4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Converted',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.successGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      return amount.toStringAsFixed(2);
    }
  }
}
