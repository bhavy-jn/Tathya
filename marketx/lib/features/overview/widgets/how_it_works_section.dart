import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_card.dart';

class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    final steps = [
      _ProcessStep(
        stepNumber: '01',
        title: 'USER SEARCH',
        subtitle: 'Product query or brand URL input',
        icon: Icons.search,
        accentColor: AppColors.mossGreen,
      ),
      _ProcessStep(
        stepNumber: '02',
        title: 'SCRAPINGDOG DATA',
        subtitle: 'Multi-platform live signal collection',
        icon: Icons.cloud_download_outlined,
        accentColor: AppColors.midnightGreen,
      ),
      _ProcessStep(
        stepNumber: '03',
        title: 'THREE ENGINES',
        subtitle: 'ClaimGap, GhostMarket & DemandGhost',
        icon: Icons.auto_awesome,
        accentColor: AppColors.rosyBrown,
      ),
      _ProcessStep(
        stepNumber: '04',
        title: 'UNIFIED INSIGHTS',
        subtitle: 'Cross-analyzed evidence synthesis',
        icon: Icons.pie_chart_outline,
        accentColor: AppColors.midnightGreen,
      ),
      _ProcessStep(
        stepNumber: '05',
        title: 'OUR RECOMMENDATION',
        subtitle: 'Evidence-backed optimal alternatives',
        icon: Icons.verified_outlined,
        accentColor: AppColors.mossGreen,
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(28),
      backgroundColor: AppColors.surfaceLight,
      child: Column(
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
                    'INTELLIGENCE ARCHITECTURE',
                    style: AppTypography.monoLabel.copyWith(
                      color: AppColors.mossGreen,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'How Tathya Processes Intelligence',
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.backgroundBeige,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.cardBorderLight),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.sync,
                      size: 14,
                      color: AppColors.darkGreen,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'End-to-End Pipeline',
                      style: AppTypography.monoLabel.copyWith(
                        fontSize: 10,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          if (isDesktop)
            Row(
              children: steps
                  .asMap()
                  .entries
                  .map((entry) {
                    final isLast = entry.key == steps.length - 1;
                    return Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _ProcessStepWidget(
                              step: entry.value,
                              index: entry.key,
                            ),
                          ),
                          if (!isLast)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4.0),
                              child: Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.mossGreen,
                                size: 22,
                              ),
                            ),
                        ],
                      ),
                    );
                  })
                  .toList(),
            )
          else
            Column(
              children: steps
                  .asMap()
                  .entries
                  .map((entry) {
                    final isLast = entry.key == steps.length - 1;
                    return Column(
                      children: [
                        _ProcessStepWidget(
                          step: entry.value,
                          index: entry.key,
                        ),
                        if (!isLast)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.mossGreen,
                              size: 24,
                            ),
                          ),
                      ],
                    );
                  })
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _ProcessStep {
  final String stepNumber;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  _ProcessStep({
    required this.stepNumber,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });
}

class _ProcessStepWidget extends StatelessWidget {
  final _ProcessStep step;
  final int index;

  const _ProcessStepWidget({
    required this.step,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundBeige,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                step.stepNumber,
                style: AppTypography.monoLabel.copyWith(
                  color: step.accentColor == AppColors.rosyBrown
                      ? const Color(0xFF8C463D)
                      : step.accentColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              Icon(
                step.icon,
                size: 18,
                color: AppColors.darkGreen,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            step.title,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            step.subtitle,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textDarkMuted,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 120).ms, duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
  }
}
