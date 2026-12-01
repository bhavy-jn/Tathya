import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/investigation_model.dart';

class InvestigationDetailDialog extends StatelessWidget {
  final InvestigationRecord record;

  const InvestigationDetailDialog({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 720),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.cardBorderLight, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGreen.withValues(alpha: 0.18),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dialog Header
              Container(
                padding: const EdgeInsets.all(28),
                decoration: const BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.mossGreen.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            record.category.toUpperCase(),
                            style: AppTypography.monoLabel.copyWith(
                              fontSize: 10,
                              color: AppColors.beige,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        StatusBadge(status: record.status),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      record.query,
                      style: AppTypography.displayMedium.copyWith(
                        color: AppColors.beige,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Investigated on ${record.date} • ${record.findingsCount} Evidence Signals Analyzed',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.mossGreen,
                      ),
                    ),
                  ],
                ),
              ),

              // Metrics Row
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _DetailMetricBox(
                            title: 'ClaimGap Score',
                            value: '${record.claimGapScore}/10',
                            subtext: record.claimGapScore > 6 ? 'High Claim Gap' : 'Moderate Gap',
                            accentColor: AppColors.rosyBrown,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DetailMetricBox(
                            title: 'Ghost Matches',
                            value: '${record.ghostMatchesCount}',
                            subtext: 'White-label/OEM matches',
                            accentColor: AppColors.midnightGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DetailMetricBox(
                            title: 'Demand Opportunity',
                            value: record.demandOpportunityLevel,
                            subtext: 'Unmet Customer Need',
                            accentColor: AppColors.mossGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Executive Summary
                    Text(
                      'Executive Summary',
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      record.summary,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textDarkSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Key Intelligence Findings
                    Text(
                      'Three Engines Findings Synthesis',
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...record.keyFindings.map((finding) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: AppCard(
                          padding: const EdgeInsets.all(14),
                          backgroundColor: AppColors.backgroundBeige,
                          borderColor: AppColors.cardBorderLight,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.auto_awesome,
                                size: 16,
                                color: AppColors.mossGreen,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  finding,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textDarkPrimary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 20),

                    // MarketX Recommendation Layer
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.darkGreen,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                color: AppColors.beige,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'TATHYA RECOMMENDATION ENGINE',
                                style: AppTypography.monoLabel.copyWith(
                                  color: AppColors.mossGreen,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            record.topRecommendation,
                            style: AppTypography.bodyMedium.copyWith(
                              color: AppColors.beige,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Actions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AppButton(
                          text: 'Close Investigation View',
                          variant: AppButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailMetricBox extends StatelessWidget {
  final String title;
  final String value;
  final String subtext;
  final Color accentColor;

  const _DetailMetricBox({
    required this.title,
    required this.value,
    required this.subtext,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.backgroundBeige,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textDarkMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.monoMetric.copyWith(
              fontSize: 20,
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 10,
              color: AppColors.textDarkSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
