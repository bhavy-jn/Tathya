import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/investigation_model.dart';
import '../../../data/mock/mock_data.dart';

class StatisticsSection extends StatelessWidget {
  const StatisticsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final stats = MockData.overviewStats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SYSTEM TELEMETRY',
                  style: AppTypography.monoLabel.copyWith(
                    color: AppColors.mossGreen,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Live Platform Intelligence Metrics',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.mossGreen.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.mossGreen.withValues(alpha: 0.3)),
              ),
              child: Text(
                'SAMPLE DEMO TELEMETRY DATA',
                style: AppTypography.monoLabel.copyWith(
                  fontSize: 10,
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        if (isDesktop)
          Row(
            children: stats
                .asMap()
                .entries
                .map((entry) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: entry.key < stats.length - 1 ? 16.0 : 0.0,
                        ),
                        child: _StatCardWidget(
                          stat: entry.value,
                          index: entry.key,
                        ),
                      ),
                    ))
                .toList(),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: ResponsiveLayout.isMobile(context) ? 1 : 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: 156,
            ),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              return _StatCardWidget(
                stat: stats[index],
                index: index,
              );
            },
          ),
      ],
    );
  }
}

class _StatCardWidget extends StatelessWidget {
  final StatMetric stat;
  final int index;

  const _StatCardWidget({
    required this.stat,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    IconData getIcon(String label) {
      if (label.contains('Products')) return Icons.analytics_outlined;
      if (label.contains('Signals')) return Icons.graphic_eq_outlined;
      if (label.contains('Relationships')) return Icons.account_tree_outlined;
      return Icons.lightbulb_outline;
    }

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  stat.label,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textDarkMuted,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                getIcon(stat.label),
                size: 20,
                color: AppColors.midnightGreen,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  stat.value,
                  style: AppTypography.monoMetric.copyWith(
                    color: AppColors.darkGreen,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.mossGreen.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  stat.changePercentage,
                  style: AppTypography.monoLabel.copyWith(
                    fontSize: 10,
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            stat.subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textDarkSecondary,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 100).ms, duration: 400.ms).slideY(begin: 0.15, end: 0);
  }
}
