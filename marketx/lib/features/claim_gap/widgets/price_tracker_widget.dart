import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/chart_card.dart';
import '../../../data/models/product_model.dart';

class PriceObservation {
  final DateTime timestamp;
  final double price;

  const PriceObservation({
    required this.timestamp,
    required this.price,
  });
}

class PriceTrackerWidget extends StatelessWidget {
  final Product product;
  final List<PriceObservation>? priceHistory;

  const PriceTrackerWidget({
    super.key,
    required this.product,
    this.priceHistory,
  });

  @override
  Widget build(BuildContext context) {
    final hasHistory = priceHistory != null && priceHistory!.length >= 2;

    double? lowestPrice;
    double? highestPrice;
    String trendText = 'Awaiting Snapshots';

    if (hasHistory) {
      final prices = priceHistory!.map((p) => p.price).toList();
      lowestPrice = prices.reduce((a, b) => a < b ? a : b);
      highestPrice = prices.reduce((a, b) => a > b ? a : b);
      if (prices.last < prices.first) {
        trendText = 'Price Dropping';
      } else if (prices.last > prices.first) {
        trendText = 'Price Increasing';
      } else {
        trendText = 'Stable';
      }
    }

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.show_chart_rounded,
                    color: AppColors.mossGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Price Observation Tracker',
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.mossGreen.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  hasHistory ? 'OBSERVATIONS: ${priceHistory!.length}' : 'PRICE SNAPSHOTS: 0',
                  style: AppTypography.monoLabel.copyWith(
                    fontSize: 10,
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // KPI Summary Row (Current, Lowest, Highest, Trend)
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _PriceKpiBox(
                label: 'Current Price',
                value: product.price,
                accentColor: AppColors.mossGreen,
              ),
              _PriceKpiBox(
                label: 'Lowest Recorded',
                value: lowestPrice != null ? '₹${lowestPrice.toInt()}' : 'N/A',
                accentColor: AppColors.midnightGreen,
              ),
              _PriceKpiBox(
                label: 'Highest Recorded',
                value: highestPrice != null ? '₹${highestPrice.toInt()}' : 'N/A',
                accentColor: AppColors.rosyBrown,
              ),
              _PriceKpiBox(
                label: 'Price Trend',
                value: trendText,
                accentColor: AppColors.darkGreen,
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (hasHistory) ...[
            // Historical Price Line Chart
            ChartCard(
              title: 'Price Observation History',
              subtitle: 'Timestamped price snapshots collected across marketplaces',
              unitLabel: 'Price (₹)',
              caption:
                  'Line chart plots actual timestamped price observations. Factual data integrity enforced (zero fake price points generated).',
              chart: SizedBox(
                height: 180,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: ((highestPrice! - lowestPrice!) / 3).clamp(100.0, 10000.0),
                      getDrawingHorizontalLine: (val) => FlLine(
                        color: AppColors.cardBorderLight,
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (val, meta) {
                            final idx = val.toInt();
                            if (idx >= 0 && idx < priceHistory!.length) {
                              final dt = priceHistory![idx].timestamp;
                              return Padding(
                                padding: const EdgeInsets.only(top: 6.0),
                                child: Text(
                                  '${dt.day}/${dt.month}',
                                  style: AppTypography.monoLabel.copyWith(
                                    fontSize: 9,
                                    color: AppColors.darkGreen,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 42,
                          getTitlesWidget: (val, meta) {
                            return Text(
                              '₹${val.toInt()}',
                              style: AppTypography.monoLabel.copyWith(
                                fontSize: 9,
                                color: AppColors.textDarkMuted,
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: priceHistory!
                            .asMap()
                            .entries
                            .map((e) => FlSpot(e.key.toDouble(), e.value.price))
                            .toList(),
                        isCurved: true,
                        color: AppColors.mossGreen,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.mossGreen.withValues(alpha: 0.12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ] else ...[
            // Polished Empty State
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.backgroundBeige,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorderLight),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.midnightGreen.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.history,
                      color: AppColors.midnightGreen,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Historical Price Observation Snapshots Pending',
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tathya enforces strict factual data integrity and does not synthesize unverified price history. Historical price fluctuation charts for "${product.name}" will populate as periodic backend observation snapshots accumulate over time.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textDarkSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PriceKpiBox extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;

  const _PriceKpiBox({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.backgroundBeige,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTypography.monoLabel.copyWith(
              fontSize: 9,
              color: AppColors.textDarkMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.monoMetric.copyWith(
              fontSize: 16,
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
