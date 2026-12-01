import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/chart_card.dart';
import '../../../data/models/ghost_market_model.dart';

class RelationshipDistributionChart extends StatelessWidget {
  final List<ProductRelationship> relationships;

  const RelationshipDistributionChart({
    super.key,
    required this.relationships,
  });

  @override
  Widget build(BuildContext context) {
    if (relationships.isEmpty) return const SizedBox.shrink();

    final exactMatches = relationships.where((r) => r.type == RelationshipType.exactMatch).length;
    final specSimilarities = relationships.where((r) => r.type == RelationshipType.specificationSimilarity).length;
    final possibleRelationships = relationships.where((r) => r.type == RelationshipType.possibleRelationship).length;
    final total = relationships.length;

    return ChartCard(
      title: 'Relationship Type Distribution',
      subtitle: 'Breakdown of candidate matches by technical relationship tier',
      unitLabel: 'Mapped Candidates',
      caption:
          'Exact Match requires direct regulatory filing / board component proof. Spec Similarity reflects overlapping hardware specs.',
      chart: SizedBox(
        height: 180,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: PieChart(
                PieChartData(
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 3,
                  centerSpaceRadius: 36,
                  sections: [
                    if (exactMatches > 0)
                      PieChartSectionData(
                        color: AppColors.rosyBrown,
                        value: exactMatches.toDouble(),
                        title: '$exactMatches',
                        radius: 38,
                        titleStyle: AppTypography.monoLabel.copyWith(
                          color: const Color(0xFF8C463D),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (specSimilarities > 0)
                      PieChartSectionData(
                        color: AppColors.midnightGreen,
                        value: specSimilarities.toDouble(),
                        title: '$specSimilarities',
                        radius: 38,
                        titleStyle: AppTypography.monoLabel.copyWith(
                          color: AppColors.beige,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    if (possibleRelationships > 0)
                      PieChartSectionData(
                        color: AppColors.mossGreen,
                        value: possibleRelationships.toDouble(),
                        title: '$possibleRelationships',
                        radius: 38,
                        titleStyle: AppTypography.monoLabel.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RelLegendRow(
                    label: 'Exact OEM / Rebadge',
                    count: '$exactMatches / $total',
                    color: AppColors.rosyBrown,
                  ),
                  const SizedBox(height: 8),
                  _RelLegendRow(
                    label: 'Spec Similarity',
                    count: '$specSimilarities / $total',
                    color: AppColors.midnightGreen,
                  ),
                  const SizedBox(height: 8),
                  _RelLegendRow(
                    label: 'Possible Relationship',
                    count: '$possibleRelationships / $total',
                    color: AppColors.mossGreen,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RelLegendRow extends StatelessWidget {
  final String label;
  final String count;
  final Color color;

  const _RelLegendRow({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textDarkPrimary,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          count,
        ),
        Text(
          count,
          style: AppTypography.monoLabel.copyWith(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
