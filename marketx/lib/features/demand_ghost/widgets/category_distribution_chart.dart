import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/chart_card.dart';
import '../../../data/models/demand_ghost_model.dart';

class CategoryDistributionChart extends StatelessWidget {
  final DemandGhostAnalysis analysis;

  const CategoryDistributionChart({
    super.key,
    required this.analysis,
  });

  @override
  Widget build(BuildContext context) {
    final Map<String, int> categoryCounts = {};

    for (final cluster in analysis.clusters) {
      final cat = cluster.category;
      categoryCounts[cat] = (categoryCounts[cat] ?? 0) + cluster.sourceCount;
    }

    if (categoryCounts.isEmpty) {
      categoryCounts[analysis.category] = 1;
    }

    final entries = categoryCounts.entries.toList();
    double maxCount = 0;
    for (final e in entries) {
      if (e.value > maxCount) maxCount = e.value.toDouble();
    }
    if (maxCount == 0) maxCount = 10;
    maxCount = (maxCount * 1.25).ceilToDouble();

    return ChartCard(
      title: 'Category-Wise Problem Signal Distribution',
      subtitle: 'Horizontal bar chart of aggregated customer problem quotes by category',
      unitLabel: 'Quote Mentions',
      caption:
          'Ranks domain categories by total customer problem quote frequency. Uses actual API response clusters.',
      chart: SizedBox(
        height: 180,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxCount,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final entry = entries[groupIndex];
                  return BarTooltipItem(
                    '${entry.key}\n${entry.value} Quote Mentions',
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
                    if (idx < 0 || idx >= entries.length) return const SizedBox.shrink();
                    final catName = entries[idx].key;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        catName.length > 12 ? '${catName.substring(0, 10)}..' : catName,
                        style: AppTypography.monoLabel.copyWith(
                          fontSize: 10,
                          color: AppColors.darkGreen,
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
                    if (value == 0 || value == maxCount) return const SizedBox.shrink();
                    return Text(
                      value.toInt().toString(),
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
              horizontalInterval: maxCount / 3,
              getDrawingHorizontalLine: (val) => FlLine(
                color: AppColors.cardBorderLight,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: entries.asMap().entries.map((e) {
              final idx = e.key;
              final entry = e.value;
              return BarChartGroupData(
                x: idx,
                barRods: [
                  BarChartRodData(
                    toY: entry.value.toDouble(),
                    color: AppColors.mossGreen,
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
