import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/chart_card.dart';
import '../../../data/models/demand_ghost_model.dart';

class OpportunityConfidenceWidget extends StatelessWidget {
  final List<DemandSignal> opportunities;

  const OpportunityConfidenceWidget({
    super.key,
    required this.opportunities,
  });

  @override
  Widget build(BuildContext context) {
    if (opportunities.isEmpty) return const SizedBox.shrink();

    return ChartCard(
      title: 'Emerging Market Opportunities & Signal Evidence Volume',
      subtitle: 'Opportunity potential level mapped separately from total discussion evidence count',
      unitLabel: 'Opportunity Matrix',
      caption:
          'Discussion Volume indicates public interest/complaints, not confirmed commercial market revenue. Opportunity level reflects structural product gap severity.',
      chart: Column(
        children: opportunities.map((opp) {
          final levelColor = opp.opportunityLevel == 'Critical'
              ? AppColors.rosyBrown
              : (opp.opportunityLevel == 'High' ? AppColors.mossGreen : AppColors.midnightGreen);

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.backgroundBeige,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        opp.title,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: levelColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: levelColor.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        'OPPORTUNITY: ${opp.opportunityLevel.toUpperCase()}',
                        style: AppTypography.monoLabel.copyWith(
                          fontSize: 9,
                          color: levelColor == AppColors.rosyBrown
                              ? const Color(0xFF8C463D)
                              : AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  opp.problemDescription,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textDarkSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.forum_outlined,
                          size: 14,
                          color: AppColors.midnightGreen,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Evidence Base: ${opp.sourceCount} user mentions',
                          style: AppTypography.monoLabel.copyWith(
                            fontSize: 11,
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Category: ${opp.category}',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10,
                        color: AppColors.textDarkMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
