import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';

class PriceTrackerEmptyState extends StatelessWidget {
  final String productName;

  const PriceTrackerEmptyState({
    super.key,
    required this.productName,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.show_chart_rounded,
                    color: AppColors.midnightGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Historical Price Observation Tracker',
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
                  color: AppColors.backgroundBeige,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.cardBorderLight),
                ),
                child: Text(
                  'PRICE SNAPSHOTS: 0',
                  style: AppTypography.monoLabel.copyWith(
                    fontSize: 10,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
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
                    color: AppColors.midnightGreen.withValues(alpha: 0.12),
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
                        'Historical Price Tracking Not Yet Available',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tathya enforces strict factual data integrity and does not synthesize unverified price history. Historical price fluctuation charts for "$productName" will populate once scheduled backend observation snapshots accumulate over time.',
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
      ),
    );
  }
}
