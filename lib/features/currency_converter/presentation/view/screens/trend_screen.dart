import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../../../../shared/widgets/custom_loading.dart';
import '../../../data/models/trend_model.dart';
import '../../bloc/currency_bloc.dart';
import '../../bloc/currency_event.dart';
import '../../bloc/currency_state.dart';

class TrendScreen extends StatefulWidget {
  final String fromCurrency;
  final String toCurrency;
  final bool isBottomSheet;

  const TrendScreen({
    super.key,
    required this.fromCurrency,
    required this.toCurrency,
    this.isBottomSheet = false,
  });

  @override
  State<TrendScreen> createState() => _TrendScreenState();
}

class _TrendScreenState extends State<TrendScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _lineAnimationController;
  late AnimationController _chipAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _lineAnimation;
  late Animation<double> _chipFadeAnimation;
  late Animation<Offset> _chipSlideAnimation;
  bool _isDisposed = false;

  int? _touchedIndex;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _lineAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _chipAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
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

    _lineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _lineAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _chipFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _chipAnimationController, curve: Curves.easeOut),
    );

    _chipSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _chipAnimationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();
    _lineAnimationController.forward();

    // Delay chip animation
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted && !_isDisposed) {
        _chipAnimationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _animationController.stop();
    _lineAnimationController.stop();
    _chipAnimationController.stop();

    _animationController.dispose();
    _lineAnimationController.dispose();
    _chipAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isBottomSheet) {
      return _buildBottomSheetContent();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.fromCurrency} to ${widget.toCurrency} Trend'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBottomSheetContent() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return BlocBuilder<CurrencyBloc, CurrencyState>(
      builder: (context, state) {
        if (state is CurrencyTrendLoaded) {
          return _buildTrendContent(state.trendData);
        }

        if (state is CurrencyError) {
          return _buildErrorState(state.message);
        }
        return const CustomLoading(message: 'Loading trend data...');
      },
    );
  }

  Widget _buildTrendContent(TrendModel trendData) {
    if (!mounted) return const SizedBox.shrink();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header card
              _buildHeaderCard(trendData),

              const Gap(24),

              // Chart
              _buildChartCard(trendData),

              const Gap(24),

              // Stats chips
              _buildStatsChips(trendData),

              const Gap(24),

              // Data table
              _buildDataTable(trendData),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(TrendModel trendData) {
    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).colorScheme.primary.withOpacity(0.1),
                Theme.of(context).colorScheme.secondary.withOpacity(0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            ),
          ),
          child: Column(
            children: [
              Text(
                '5-Day Exchange Rate Trend',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Gap(8),
              Text(
                '${trendData.fromCurrency} to ${trendData.toCurrency}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(duration: const Duration(milliseconds: 600))
        .slideY(
          begin: 0.3,
          end: 0,
          duration: const Duration(milliseconds: 600),
        );
  }

  Widget _buildChartCard(TrendModel trendData) {
    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Exchange Rate Chart',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Gap(20),
              SizedBox(
                height: 300,
                child: AnimatedBuilder(
                  animation: _lineAnimation,
                  builder: (context, child) {
                    if (!mounted) return const SizedBox.shrink();
                    return LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: true,
                          horizontalInterval: 1,
                          verticalInterval: 1,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withOpacity(0.2),
                              strokeWidth: 1,
                            );
                          },
                          getDrawingVerticalLine: (value) {
                            return FlLine(
                              color: Theme.of(
                                context,
                              ).colorScheme.outline.withOpacity(0.2),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() <
                                    trendData.dataPoints.length) {
                                  return Text(
                                    trendData
                                        .dataPoints[value.toInt()]
                                        .formattedDate,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  );
                                }
                                return const Text('');
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 1,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toStringAsFixed(2),
                                  style: Theme.of(context).textTheme.bodySmall,
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.outline.withOpacity(0.2),
                          ),
                        ),
                        minX: 0,
                        maxX: (trendData.dataPoints.length - 1).toDouble(),
                        minY: trendData.minValue * 0.95,
                        maxY: trendData.maxValue * 1.05,
                        lineTouchData: LineTouchData(
                          enabled: true,
                          touchTooltipData: LineTouchTooltipData(
                            tooltipRoundedRadius: 8,
                            tooltipPadding: const EdgeInsets.all(12),
                            tooltipMargin: 8,
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((touchedSpot) {
                                final index = touchedSpot.x.toInt();
                                if (index >= 0 &&
                                    index < trendData.dataPoints.length) {
                                  final point = trendData.dataPoints[index];
                                  return LineTooltipItem(
                                    '${point.formattedDate}\n${point.value.toStringAsFixed(4)}',
                                    TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onInverseSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                }
                                return null;
                              }).toList();
                            },
                          ),
                          touchCallback: (event, response) {
                            if (response?.lineBarSpots != null &&
                                response!.lineBarSpots!.isNotEmpty) {
                              setState(() {
                                _touchedIndex = response.lineBarSpots!.first.x
                                    .toInt();
                              });
                            }
                          },
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: trendData.dataPoints.asMap().entries.map((
                              entry,
                            ) {
                              final progress = _lineAnimation.value;
                              final spotIndex = entry.key;
                              final totalSpots = trendData.dataPoints.length;

                              // Only show spots up to the current animation progress
                              if (spotIndex / (totalSpots - 1) <= progress) {
                                return FlSpot(
                                  entry.key.toDouble(),
                                  entry.value.value,
                                );
                              }
                              return FlSpot(entry.key.toDouble(), 0);
                            }).toList(),
                            isCurved: true,
                            gradient: LinearGradient(
                              colors: [
                                Theme.of(context).colorScheme.primary,
                                Theme.of(context).colorScheme.secondary,
                              ],
                            ),
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                final progress = _lineAnimation.value;
                                final spotIndex = index;
                                final totalSpots = trendData.dataPoints.length;

                                // Only show dots up to the current animation progress
                                if (spotIndex / (totalSpots - 1) <= progress) {
                                  return FlDotCirclePainter(
                                    radius: 6,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    strokeWidth: 3,
                                    strokeColor: Colors.white,
                                  );
                                }
                                return FlDotCirclePainter(
                                  radius: 0,
                                  color: Colors.transparent,
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Theme.of(
                                    context,
                                  ).colorScheme.primary.withOpacity(0.3),
                                  Theme.of(
                                    context,
                                  ).colorScheme.primary.withOpacity(0.1),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 800),
          delay: const Duration(milliseconds: 200),
        )
        .slideY(
          begin: 0.3,
          end: 0,
          duration: const Duration(milliseconds: 800),
          delay: const Duration(milliseconds: 200),
        );
  }

  Widget _buildStatsChips(TrendModel trendData) {
    if (!mounted) return const SizedBox.shrink();

    return FadeTransition(
      opacity: _chipFadeAnimation,
      child: SlideTransition(
        position: _chipSlideAnimation,
        child: Row(
          children: [
            Expanded(
              child: _buildStatChip(
                'Min',
                trendData.minValue.toStringAsFixed(4),
                Icons.trending_down,
                Theme.of(context).colorScheme.error,
                0,
              ),
            ),
            const Gap(12),
            Expanded(
              child: _buildStatChip(
                'Average',
                trendData.averageValue.toStringAsFixed(4),
                Icons.trending_flat,
                Theme.of(context).colorScheme.primary,
                200,
              ),
            ),
            const Gap(12),
            Expanded(
              child: _buildStatChip(
                'Max',
                trendData.maxValue.toStringAsFixed(4),
                Icons.trending_up,
                Theme.of(context).colorScheme.secondary,
                400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(
    String title,
    String value,
    IconData icon,
    Color color,
    int delay,
  ) {
    return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              const Gap(8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.7),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 600),
          delay: Duration(milliseconds: delay),
        )
        .slideY(
          begin: 0.3,
          end: 0,
          duration: const Duration(milliseconds: 600),
          delay: Duration(milliseconds: delay),
        );
  }

  Widget _buildDataTable(TrendModel trendData) {
    return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily Rates',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Gap(16),
              ...trendData.dataPoints.asMap().entries.map((entry) {
                final index = entry.key;
                final point = entry.value;
                return _buildDataRow(point, index);
              }),
            ],
          ),
        )
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 600),
          delay: const Duration(milliseconds: 600),
        )
        .slideY(
          begin: 0.3,
          end: 0,
          duration: const Duration(milliseconds: 600),
          delay: const Duration(milliseconds: 600),
        );
  }

  Widget _buildDataRow(TrendDataPoint point, int index) {
    return Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: _touchedIndex == index
                ? Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.5),
                    width: 2,
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  point.formattedDate,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              const Gap(8),
              Text(
                point.value.toStringAsFixed(4),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        )
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 400),
          delay: Duration(milliseconds: 800 + (index * 100)),
        )
        .slideX(
          begin: 0.2,
          end: 0,
          duration: const Duration(milliseconds: 400),
          delay: Duration(milliseconds: 800 + (index * 100)),
        );
  }

  Widget _buildErrorState(String message) {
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
              'Failed to load trend data',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Gap(8),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(24),
            ElevatedButton(
              onPressed: () {
                context.read<CurrencyBloc>().add(
                  CurrencyTrendRequested(
                    from: widget.fromCurrency,
                    to: widget.toCurrency,
                  ),
                );
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
