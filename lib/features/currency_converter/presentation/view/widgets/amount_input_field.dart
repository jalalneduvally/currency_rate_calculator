import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/app_theme.dart';

class AmountInputField extends StatefulWidget {
  final double amount;
  final Function(double) onAmountChanged;

  const AmountInputField({
    super.key,
    required this.amount,
    required this.onAmountChanged,
  });

  @override
  State<AmountInputField> createState() => _AmountInputFieldState();
}

class _AmountInputFieldState extends State<AmountInputField>
    with TickerProviderStateMixin {
  late TextEditingController _controller;
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.amount.toString());

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _handleAmountChange(String value) {
    if (value.isEmpty) {
      widget.onAmountChanged(0.0);
      return;
    }

    final amount = double.tryParse(value);
    if (amount != null && amount > 0) {
      widget.onAmountChanged(amount);
      setState(() {
        _hasError = false;
      });
    } else {
      setState(() {
        _hasError = true;
      });
      _bounceController.forward().then((_) {
        _bounceController.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: AppTheme.lightPrimaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.attach_money,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const Gap(8),
                Text(
                  'Amount to Convert',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Gap(16),

            AnimatedBuilder(
              animation: _bounceAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _bounceAnimation.value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _hasError
                              ? AppTheme.errorRed.withOpacity(0.2)
                              : AppTheme.primaryPurple.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d*'),
                        ),
                      ],
                      onChanged: _handleAmountChange,
                      decoration: InputDecoration(
                        hintText: 'Enter amount to convert',
                        hintStyle: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.5),
                          fontSize: 16,
                        ),
                        prefixIcon: Container(
                          margin: const EdgeInsets.all(8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: _hasError
                                ? LinearGradient(
                                    colors: [
                                      AppTheme.errorRed.withOpacity(0.1),
                                      AppTheme.errorRed.withOpacity(0.05),
                                    ],
                                  )
                                : AppTheme.lightPrimaryGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet,
                            color: _hasError ? AppTheme.errorRed : Colors.white,
                            size: 20,
                          ),
                        ),
                        suffixIcon: widget.amount > 0
                            ? Container(
                                margin: const EdgeInsets.all(12),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.successGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.check_circle,
                                  color: AppTheme.successGreen,
                                  size: 20,
                                ),
                              )
                            : null,
                        errorText: _hasError
                            ? 'Please enter a valid amount'
                            : null,
                        errorStyle: TextStyle(
                          color: AppTheme.errorRed,
                          fontSize: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: _hasError
                                ? AppTheme.errorRed
                                : AppTheme.primaryPurple.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: _hasError
                                ? AppTheme.errorRed
                                : Theme.of(
                                    context,
                                  ).colorScheme.outline.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: _hasError
                                ? AppTheme.errorRed
                                : AppTheme.primaryPurple,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF1E293B)
                            : Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                );
              },
            ),

            const Gap(16),

            // Enhanced quick amount buttons
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Amounts',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
                const Gap(8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _QuickAmountButton(
                      label: '100',
                      onTap: () {
                        _controller.text = '100';
                        _handleAmountChange('100');
                      },
                    ),
                    _QuickAmountButton(
                      label: '500',
                      onTap: () {
                        _controller.text = '500';
                        _handleAmountChange('500');
                      },
                    ),
                    _QuickAmountButton(
                      label: '1,000',
                      onTap: () {
                        _controller.text = '1000';
                        _handleAmountChange('1000');
                      },
                    ),
                    _QuickAmountButton(
                      label: '5,000',
                      onTap: () {
                        _controller.text = '5000';
                        _handleAmountChange('5000');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        )
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 600),
          delay: const Duration(milliseconds: 100),
        )
        .slideY(
          begin: 0.3,
          end: 0,
          duration: const Duration(milliseconds: 600),
          delay: const Duration(milliseconds: 100),
        );
  }
}

class _QuickAmountButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickAmountButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryPurple.withOpacity(0.1),
              AppTheme.secondaryPurple.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.primaryPurple.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryPurple.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryPurple,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ).animate().scale(duration: 150.ms);
  }
}
