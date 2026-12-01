import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/chart_card.dart';
import '../../../data/models/claim_gap_model.dart';

class ClaimConfidenceChart extends StatelessWidget {
  final ClaimGapAnalysis analysis;

  const ClaimConfidenceChart({
    super.key,
    required this.analysis,
  });

  @override
  Widget build(BuildContext context) {
    final claims = analysis.claims;
    if (claims.isEmpty) return const SizedBox.shrink();

    double maxY = 0;
    for (final claim in claims) {
      if (claim.supportingCount > maxY) maxY = claim.supportingCount.toDouble();
      if (claim.contradictingCount > maxY) maxY = claim.contradictingCount.toDouble();
    }
    if (maxY == 0) maxY = 100;
    maxY = (maxY * 1.2).ceilToDouble();

    return ChartCard(
      title: 'Claim-Wise Evidence Ratio & Confidence',
      subtitle: 'Supporting vs Contradicting evidence datapoint counts per claim',
      unitLabel: 'Datapoints Count',
      caption:
          'Ratio compares supporting user/benchmarked logs vs. contradicting signals. Higher green bar indicates stronger claim validity.',
      chart: SizedBox(
        height: 200,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxY,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  final claim = claims[groupIndex];
                  final label = rodIndex == 0 ? 'Supporting' : 'Contradicting';
                  final count = rodIndex == 0
                      ? claim.supportingCount
                      : claim.contradictingCount;
                  return BarTooltipItem(
                    '${claim.category}\n$label: $count datapoints',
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
                    final index = value.toInt();
                    if (index < 0 || index >= claims.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Claim ${index + 1}',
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
                  reservedSize: 36,
                  getTitlesWidget: (value, meta) {
                    if (value == 0 || value == maxY) return const SizedBox.shrink();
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
              horizontalInterval: maxY / 4,
              getDrawingHorizontalLine: (value) => FlLine(
                color: AppColors.cardBorderLight,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: claims.asMap().entries.map((entry) {
              final idx = entry.key;
              final c = entry.value;
              return BarChartGroupData(
                x: idx,
                barRods: [
                  BarChartRodData(
                    toY: c.supportingCount.toDouble(),
                    color: AppColors.mossGreen,
                    width: 14,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  BarChartRodData(
                    toY: c.contradictingCount.toDouble(),
                    color: AppColors.rosyBrown,
                    width: 14,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
      legend: Wrap(
        alignment: WrapAlignment.center,
        spacing: 20,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: AppColors.mossGreen, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 6),
              Text('Supporting Evidence', style: AppTypography.bodySmall.copyWith(color: AppColors.textDarkPrimary, fontSize: 11)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: AppColors.rosyBrown, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 6),
              Text('Contradicting Evidence', style: AppTypography.bodySmall.copyWith(color: AppColors.textDarkPrimary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
