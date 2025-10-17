import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';

import '../../../data/models/conversion_model.dart';
import '../../../data/models/currency_model.dart';

class RecentConversions extends StatelessWidget {
  final List<ConversionModel> conversions;
  final Function(ConversionModel) onConversionSelected;

  const RecentConversions({
    super.key,
    required this.conversions,
    required this.onConversionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Conversions',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const Gap(16),

        SizedBox(
          height: 105,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: conversions.length,
            itemBuilder: (context, index) {
              final conversion = conversions[index];
              return _RecentConversionCard(
                    conversion: conversion,
                    onTap: () => onConversionSelected(conversion),
                  )
                  .animate()
                  .fadeIn(
                    duration: const Duration(milliseconds: 400),
                    delay: Duration(milliseconds: index * 100),
                  )
                  .slideX(
                    begin: 0.3,
                    end: 0,
                    duration: const Duration(milliseconds: 400),
                    delay: Duration(milliseconds: index * 100),
                  );
            },
          ),
        ),
      ],
    );
  }
}

class _RecentConversionCard extends StatelessWidget {
  final ConversionModel conversion;
  final VoidCallback onTap;

  const _RecentConversionCard({required this.conversion, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fromCurrency = CurrencyData.getCurrencyByCode(conversion.base);
    final toCurrencyCode = conversion.result.conversions.keys.first;
    final toCurrency = CurrencyData.getCurrencyByCode(toCurrencyCode);
    final convertedAmount =
        conversion.result.conversions[toCurrencyCode] ?? 0.0;

    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Currency pair
                Row(
                  children: [
                    if (fromCurrency != null) ...[
                      Text(
                        fromCurrency.flag,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const Gap(3),
                      Flexible(
                        child: Text(
                          fromCurrency.code,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                    const Gap(6),
                    Icon(
                      Icons.arrow_forward,
                      size: 14,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.5),
                    ),
                    const Gap(6),
                    if (toCurrency != null) ...[
                      Text(
                        toCurrency.flag,
                        style: const TextStyle(fontSize: 14),
                      ),
                      const Gap(3),
                      Flexible(
                        child: Text(
                          toCurrency.code,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ],
                ),

                const Gap(8),

                // Amount
                Flexible(
                  child: Text(
                    '${fromCurrency?.symbol ?? '\$'}${double.parse(conversion.amount).toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),

                const Gap(3),

                // Converted amount
                Flexible(
                  child: Text(
                    '${toCurrency?.symbol ?? '\$'}${convertedAmount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),

                const Gap(6),

                // Rate
                Flexible(
                  child: Text(
                    'Rate: ${conversion.result.rate.toStringAsFixed(4)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                      fontSize: 10,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
