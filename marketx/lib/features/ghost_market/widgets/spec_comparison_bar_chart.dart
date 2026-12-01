import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/chart_card.dart';
import '../../../data/models/ghost_market_model.dart';
import '../../../data/models/product_model.dart';

class SpecComparisonBarChart extends StatelessWidget {
  final Product centralProduct;
  final List<ProductRelationship> relationships;

  const SpecComparisonBarChart({
    super.key,
    required this.centralProduct,
    required this.relationships,
  });

  @override
  Widget build(BuildContext context) {
    // Extract comparable numeric attribute (Similarity Score % and Price value)
    final items = [
      _SpecItem(
        name: '${centralProduct.brand} (Target)',
        score: 100.0,
        priceText: centralProduct.price,
        isCentral: true,
      ),
      ...relationships.map((rel) => _SpecItem(
            name: rel.targetBrand,
            score: rel.similarityScore,
            priceText: rel.targetPrice,
            isCentral: false,
          )),
    ];

    return ChartCard(
      title: 'Cross-Brand Product Similarity Index',
      subtitle: 'Quantified hardware architecture & specification similarity score (%)',
      unitLabel: 'Similarity Score %',
      caption:
          'High specification similarity indicates matching hardware architecture, but does NOT constitute proof of a common OEM manufacturer unless verified by regulatory filings.',
      chart: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: 100,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final item = items[groupIndex];
                  return BarTooltipItem(
                    '${item.name}\nSimilarity: ${item.score.toStringAsFixed(1)}%\nPrice: ${item.priceText}',
                    AppTypography.bodySmall.copyWith(
                      color: AppColors.beige,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= items.length) return const SizedBox.shrink();
                    final item = items[idx];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        item.isCentral ? 'Target' : 'Candidate $idx',
                        style: AppTypography.monoLabel.copyWith(
                          fontSize: 10,
                          color: item.isCentral ? AppColors.mossGreen : AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (value, meta) {
                    if (value == 0 || value == 100) return const SizedBox.shrink();
                    return Text(
                      '${value.toInt()}%',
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
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 25,
              getDrawingHorizontalLine: (value) => FlLine(
                color: AppColors.cardBorderLight,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: items.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              return BarChartGroupData(
                x: idx,
                barRods: [
                  BarChartRodData(
                    toY: item.score,
                    color: item.isCentral ? AppColors.darkGreen : AppColors.midnightGreen,
                    width: 18,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _SpecItem {
  final String name;
  final double score;
  final String priceText;
  final bool isCentral;

  _SpecItem({
    required this.name,
    required this.score,
    required this.priceText,
    required this.isCentral,
  });
}
