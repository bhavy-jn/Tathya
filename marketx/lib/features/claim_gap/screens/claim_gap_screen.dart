import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/kpi_summary_card.dart';

import '../../../data/models/claim_gap_model.dart';
import '../widgets/claim_verdict_chart.dart';
import '../widgets/claim_confidence_chart.dart';
import '../widgets/price_tracker_widget.dart';

class ClaimGapScreen extends ConsumerWidget {
  const ClaimGapScreen({super.key});

  Color _getStatusColor(ClaimEvaluationStatus status) {
    switch (status) {
      case ClaimEvaluationStatus.supported:
        return AppColors.mossGreen;
      case ClaimEvaluationStatus.contradicted:
        return AppColors.rosyBrown;
      case ClaimEvaluationStatus.mixed:
        return AppColors.midnightGreen;
      case ClaimEvaluationStatus.inconclusive:
        return const Color(0xFF6B8043);
      case ClaimEvaluationStatus.insufficientEvidence:
        return AppColors.textDarkMuted;
    }
  }

  String _getStatusText(ClaimEvaluationStatus status) {
    switch (status) {
      case ClaimEvaluationStatus.supported:
        return 'SUPPORTED';
      case ClaimEvaluationStatus.contradicted:
        return 'CONTRADICTED';
      case ClaimEvaluationStatus.mixed:
        return 'MIXED EVIDENCE';
      case ClaimEvaluationStatus.inconclusive:
        return 'INCONCLUSIVE';
      case ClaimEvaluationStatus.insufficientEvidence:
        return 'INSUFFICIENT DATA';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(selectedProductProvider);
    final analysisAsync = ref.watch(claimGapAnalysisProvider(product.id));
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return analysisAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Failed to load ClaimGap analysis',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.darkGreen),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Retry',
                  onPressed: () => ref.invalidate(claimGapAnalysisProvider(product.id)),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (analysis) => SingleChildScrollView(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner & Product Overview (A)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.darkGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.rosyBrown.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.rosyBrown.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          'ENGINE 01 • CLAIMGAP ANALYSIS',
                          style: AppTypography.monoLabel.copyWith(
                            fontSize: 10,
                            color: AppColors.beige,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.mossGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.analytics, size: 16, color: AppColors.darkGreen),
                            const SizedBox(width: 6),
                            Text(
                              'Claim Gap Score: ${analysis.overallScore} / 10',
                              style: AppTypography.monoLabel.copyWith(
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: AppColors.mossGreen,
                        child: Text(
                          product.brand.isNotEmpty ? product.brand.substring(0, 1) : 'M',
                          style: AppTypography.displayMedium.copyWith(
                            color: AppColors.darkGreen,
                            fontSize: 24,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: AppTypography.displayMedium.copyWith(
                                color: AppColors.beige,
                                fontSize: 24,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${product.brand} • ${product.price} • ${product.category} • Model ${product.modelNumber}',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.mossGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // KPI Summary Row
            LayoutBuilder(
              builder: (context, constraints) {
                final kpiWidth = constraints.maxWidth > 900
                    ? (constraints.maxWidth - 36) / 4
                    : (constraints.maxWidth > 600 ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth);

                final totalSources = analysis.claims.expand((c) => c.evidenceSources).length;
                final verifiedSources = analysis.claims.expand((c) => c.evidenceSources).where((e) => e.isVerifiedFact).length;
                final verifiedPct = totalSources > 0 ? ((verifiedSources / totalSources) * 100).round() : 0;

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: kpiWidth,
                      child: KpiSummaryCard(
                        title: 'Claim Gap Score',
                        value: '${analysis.overallScore} / 10',
                        subtitle: analysis.overallScore > 5 ? 'High Claim Discrepancy' : 'Low Claim Gap',
                        icon: Icons.analytics_outlined,
                        accentColor: analysis.overallScore > 5 ? AppColors.rosyBrown : AppColors.mossGreen,
                        badgeText: 'SYNTHESIS',
                      ),
                    ),
                    SizedBox(
                      width: kpiWidth,
                      child: KpiSummaryCard(
                        title: 'Extracted Claims',
                        value: '${analysis.claims.length}',
                        subtitle: 'Primary marketing promises',
                        icon: Icons.assignment_late_outlined,
                        accentColor: AppColors.midnightGreen,
                        badgeText: 'AUDITED',
                      ),
                    ),
                    SizedBox(
                      width: kpiWidth,
                      child: KpiSummaryCard(
                        title: 'Verified Benchmarks',
                        value: '$verifiedPct%',
                        subtitle: '$verifiedSources of $totalSources lab benchmarks',
                        icon: Icons.verified,
                        accentColor: AppColors.mossGreen,
                        badgeText: 'FACT CHECKED',
                      ),
                    ),
                    SizedBox(
                      width: kpiWidth,
                      child: KpiSummaryCard(
                        title: 'Customer Satisfaction',
                        value: '${analysis.positivePercentage.round()}%',
                        subtitle: '${analysis.negativePercentage.round()}% discrepancy signals',
                        icon: Icons.sentiment_satisfied_alt,
                        accentColor: AppColors.mossGreen,
                        badgeText: 'FEEDBACK',
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 28),

            // Analytics Section (E & C)
            Text(
              'Sentiment Distribution & Evidence Analytics',
              style: AppTypography.titleLarge.copyWith(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 4,
                    child: _SentimentDistributionCard(analysis: analysis),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 6,
                    child: _ComplaintsAndAppreciationsCard(analysis: analysis),
                  ),
                ],
              )
            else
              Column(
                children: [
                  _SentimentDistributionCard(analysis: analysis),
                  const SizedBox(height: 16),
                  _ComplaintsAndAppreciationsCard(analysis: analysis),
                ],
              ),

            const SizedBox(height: 24),

            // Visualization Charts: Verdict Distribution & Claim-Wise Evidence Ratio
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClaimVerdictChart(analysis: analysis),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ClaimConfidenceChart(analysis: analysis),
                  ),
                ],
              )
            else
              Column(
                children: [
                  ClaimVerdictChart(analysis: analysis),
                  const SizedBox(height: 16),
                  ClaimConfidenceChart(analysis: analysis),
                ],
              ),

            const SizedBox(height: 24),

            // Price Tracker Line Chart / Snapshot Observation Tracker
            PriceTrackerWidget(product: product),

            const SizedBox(height: 36),

            // Claim Evaluation Matrix (B & D)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 6,
              children: [
                Text(
                  'Extracted Brand Claims vs Real Evidence (${analysis.claims.length})',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'N=${product.reviewCount} Evidence Datapoints Evaluated',
                  style: AppTypography.monoLabel.copyWith(
                    color: AppColors.textDarkMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            ...analysis.claims.asMap().entries.map((entry) {
              final index = entry.key;
              final claim = entry.value;
              final statusColor = _getStatusColor(claim.status);

              return Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: AppCard(
                  padding: const EdgeInsets.all(24),
                  borderColor: statusColor.withValues(alpha: 0.4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundBeige,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.cardBorderLight),
                            ),
                            child: Text(
                              claim.category.toUpperCase(),
                              style: AppTypography.monoLabel.copyWith(
                                fontSize: 10,
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                            ),
                            child: Text(
                              _getStatusText(claim.status),
                              style: AppTypography.monoLabel.copyWith(
                                fontSize: 10,
                                color: statusColor == AppColors.rosyBrown
                                    ? const Color(0xFF8C463D)
                                    : (statusColor == AppColors.mossGreen
                                        ? AppColors.darkGreen
                                        : statusColor),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '"${claim.originalClaim}"',
                        style: AppTypography.titleMedium.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        claim.explanation,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textDarkSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Supporting vs Contradicting metrics
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _EvidenceMetricBadge(
                            label: 'Supporting Evidence',
                            count: claim.supportingCount,
                            color: AppColors.mossGreen,
                            icon: Icons.thumb_up_outlined,
                          ),
                          _EvidenceMetricBadge(
                            label: 'Contradicting Evidence',
                            count: claim.contradictingCount,
                            color: AppColors.rosyBrown,
                            icon: Icons.thumb_down_outlined,
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 14),

                      // Evidence Sources Excerpts (F)
                      Text(
                        'EVIDENCE SOURCES & BENCHMARKS (${claim.evidenceSources.length})',
                        style: AppTypography.monoLabel.copyWith(
                          color: AppColors.mossGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...claim.evidenceSources.map((ev) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundBeige,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.cardBorderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Wrap(
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        Icon(
                                          ev.isVerifiedFact
                                              ? Icons.verified
                                              : Icons.record_voice_over,
                                          size: 14,
                                          color: ev.isVerifiedFact
                                              ? AppColors.mossGreen
                                              : AppColors.midnightGreen,
                                        ),
                                        Text(
                                          ev.sourceName,
                                          style: AppTypography.labelMedium.copyWith(
                                            color: AppColors.darkGreen,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (ev.isVerifiedFact)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.mossGreen.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              'VERIFIED BENCHMARK',
                                              style: AppTypography.monoLabel.copyWith(
                                                fontSize: 8,
                                                color: AppColors.darkGreen,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    ev.date,
                                    style: AppTypography.bodySmall.copyWith(
                                      fontSize: 10,
                                      color: AppColors.textDarkMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '"${ev.excerpt}"',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textDarkPrimary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ).animate().fadeIn(delay: (index * 120).ms, duration: 400.ms),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SentimentDistributionCard extends StatelessWidget {
  final ClaimGapAnalysis analysis;

  const _SentimentDistributionCard({required this.analysis});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer Sentiment Breakdown',
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: analysis.positivePercentage.toInt().clamp(1, 100),
                child: Container(
                  height: 12,
                  decoration: const BoxDecoration(
                    color: AppColors.mossGreen,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(6),
                      bottomLeft: Radius.circular(6),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: analysis.mixedPercentage.toInt().clamp(1, 100),
                child: Container(
                  height: 12,
                  color: AppColors.midnightGreen,
                ),
              ),
              Expanded(
                flex: analysis.negativePercentage.toInt().clamp(1, 100),
                child: Container(
                  height: 12,
                  decoration: const BoxDecoration(
                    color: AppColors.rosyBrown,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(6),
                      bottomRight: Radius.circular(6),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SentimentLegendItem(
            label: 'Positive Feedback',
            percentage: '${analysis.positivePercentage}%',
            color: AppColors.mossGreen,
          ),
          const SizedBox(height: 8),
          _SentimentLegendItem(
            label: 'Mixed / Conditional Feedback',
            percentage: '${analysis.mixedPercentage}%',
            color: AppColors.midnightGreen,
          ),
          const SizedBox(height: 8),
          _SentimentLegendItem(
            label: 'Negative / Discrepancy Signals',
            percentage: '${analysis.negativePercentage}%',
            color: AppColors.rosyBrown,
          ),
        ],
      ),
    );
  }
}

class _SentimentLegendItem extends StatelessWidget {
  final String label;
  final String percentage;
  final Color color;

  const _SentimentLegendItem({
    required this.label,
    required this.percentage,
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
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textDarkPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          percentage,
          style: AppTypography.monoLabel.copyWith(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ComplaintsAndAppreciationsCard extends StatelessWidget {
  final ClaimGapAnalysis analysis;

  const _ComplaintsAndAppreciationsCard({required this.analysis});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.rosyBrown),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Common Customer Discrepancies',
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...analysis.commonComplaints.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ',
                        style: TextStyle(color: AppColors.rosyBrown, fontWeight: FontWeight.bold)),
                    Expanded(
                        child: Text(c,
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.textDarkSecondary))),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.thumb_up_alt_outlined, size: 18, color: AppColors.mossGreen),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Frequently Appreciated Features',
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...analysis.appreciatedFeatures.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ',
                        style: TextStyle(color: AppColors.mossGreen, fontWeight: FontWeight.bold)),
                    Expanded(
                        child: Text(a,
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.textDarkSecondary))),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _EvidenceMetricBadge extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _EvidenceMetricBadge({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 14,
              color: color == AppColors.rosyBrown
                  ? const Color(0xFF8C463D)
                  : AppColors.darkGreen),
          const SizedBox(width: 6),
          Text(
            '$label: $count',
            style: AppTypography.monoLabel.copyWith(
              fontSize: 11,
              color: color == AppColors.rosyBrown
                  ? const Color(0xFF8C463D)
                  : AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
