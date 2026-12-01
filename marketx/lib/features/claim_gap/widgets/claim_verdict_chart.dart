import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/chart_card.dart';
import '../../../data/models/claim_gap_model.dart';

class ClaimVerdictChart extends StatefulWidget {
  final ClaimGapAnalysis analysis;

  const ClaimVerdictChart({
    super.key,
    required this.analysis,
  });

  @override
  State<ClaimVerdictChart> createState() => _ClaimVerdictChartState();
}

class _ClaimVerdictChartState extends State<ClaimVerdictChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final supported = widget.analysis.supportedCount;
    final contradicted = widget.analysis.contradictedCount;
    final mixed = widget.analysis.mixedCount;
    final inconclusive = widget.analysis.inconclusiveCount;
    final insufficient = widget.analysis.insufficientCount;
    final total = widget.analysis.claims.length;

    if (total == 0) {
      return const SizedBox.shrink();
    }

    return ChartCard(
      title: 'Claim Evaluation Verdict Distribution',
      subtitle: 'Breakdown of extracted brand claims by evidence verdict',
      unitLabel: 'Verdict Ratio',
      caption:
          'Verdict distribution reflects multi-source evidence synthesis across all extracted brand claims.',
      chart: SizedBox(
        height: 180,
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          _touchedIndex = -1;
                          return;
                        }
                        _touchedIndex = pieTouchResponse
                            .touchedSection!.touchedSectionIndex;
                      });
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 3,
                  centerSpaceRadius: 36,
                  sections: [
                    if (supported > 0)
                      PieChartSectionData(
                        color: AppColors.mossGreen,
                        value: supported.toDouble(),
                        title: '${((supported / total) * 100).round()}%',
                        radius: _touchedIndex == 0 ? 46 : 38,
                        titleStyle: AppTypography.monoLabel.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    if (contradicted > 0)
                      PieChartSectionData(
                        color: AppColors.rosyBrown,
                        value: contradicted.toDouble(),
                        title: '${((contradicted / total) * 100).round()}%',
                        radius: _touchedIndex == 1 ? 46 : 38,
                        titleStyle: AppTypography.monoLabel.copyWith(
                          color: const Color(0xFF8C463D),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    if (mixed > 0)
                      PieChartSectionData(
                        color: AppColors.midnightGreen,
                        value: mixed.toDouble(),
                        title: '${((mixed / total) * 100).round()}%',
                        radius: _touchedIndex == 2 ? 46 : 38,
                        titleStyle: AppTypography.monoLabel.copyWith(
                          color: AppColors.beige,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    if (inconclusive > 0)
                      PieChartSectionData(
                        color: const Color(0xFF6B8043),
                        value: inconclusive.toDouble(),
                        title: '${((inconclusive / total) * 100).round()}%',
                        radius: _touchedIndex == 3 ? 46 : 38,
                        titleStyle: AppTypography.monoLabel.copyWith(
                          color: AppColors.beige,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    if (insufficient > 0)
                      PieChartSectionData(
                        color: AppColors.textDarkMuted,
                        value: insufficient.toDouble(),
                        title: '${((insufficient / total) * 100).round()}%',
                        radius: _touchedIndex == 4 ? 46 : 38,
                        titleStyle: AppTypography.monoLabel.copyWith(
                          color: AppColors.beige,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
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
                  _VerdictLegendRow(
                    label: 'Supported',
                    count: '$supported / $total',
                    color: AppColors.mossGreen,
                  ),
                  const SizedBox(height: 6),
                  _VerdictLegendRow(
                    label: 'Contradicted',
                    count: '$contradicted / $total',
                    color: AppColors.rosyBrown,
                  ),
                  const SizedBox(height: 6),
                  _VerdictLegendRow(
                    label: 'Mixed Evidence',
                    count: '$mixed / $total',
                    color: AppColors.midnightGreen,
                  ),
                  if (inconclusive > 0) ...[
                    const SizedBox(height: 6),
                    _VerdictLegendRow(
                      label: 'Inconclusive',
                      count: '$inconclusive / $total',
                      color: const Color(0xFF6B8043),
                    ),
                  ],
                  if (insufficient > 0) ...[
                    const SizedBox(height: 6),
                    _VerdictLegendRow(
                      label: 'Insufficient Data',
                      count: '$insufficient / $total',
                      color: AppColors.textDarkMuted,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerdictLegendRow extends StatelessWidget {
  final String label;
  final String count;
  final Color color;

  const _VerdictLegendRow({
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
