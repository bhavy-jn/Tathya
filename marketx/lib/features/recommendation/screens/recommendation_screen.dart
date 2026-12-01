import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';

import '../../../data/models/recommendation_model.dart';
import '../../../data/models/product_model.dart';

class RecommendationScreen extends ConsumerWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(selectedProductProvider);
    final recommendationAsync = ref.watch(recommendationProvider(product.id));
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return recommendationAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Failed to load Recommendation',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.darkGreen),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Retry',
                  onPressed: () => ref.invalidate(recommendationProvider(product.id)),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (rec) {
        final original = rec.originalProduct;
        final recommended = rec.recommendedProduct;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Prominent Recommendation Header Banner (D)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkGreen.withValues(alpha: 0.25),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.mossGreen,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'RECOMMENDATION LAYER',
                            style: AppTypography.monoLabel.copyWith(
                              fontSize: 10,
                              color: AppColors.darkGreen,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.beige.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'EVIDENCE-BACKED EVALUATION',
                            style: AppTypography.monoLabel.copyWith(
                              fontSize: 10,
                              color: AppColors.beige,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_user_outlined,
                          color: AppColors.beige,
                          size: 32,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tathya Recommendation Engine',
                                style: AppTypography.displayMedium.copyWith(
                                  color: AppColors.beige,
                                  fontSize: 26,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Evaluated against ClaimGap evidence, GhostMarket OEM matches, and DemandGhost customer feedback.',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.mossGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.beige.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border:
                            Border.all(color: AppColors.mossGreen.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        rec.selectionReason,
                        style: AppTypography.bodyLarge.copyWith(
                          color: AppColors.beige,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Side-by-side Product Comparison Cards (A)
              Text(
                'Searched Target vs Recommended Alternative',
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
                      child: _ProductComparisonCard(
                        product: original,
                        isRecommended: false,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _ProductComparisonCard(
                        product: recommended,
                        isRecommended: true,
                        deltaText: rec.customerFeedbackDelta,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _ProductComparisonCard(
                      product: original,
                      isRecommended: false,
                    ),
                    const SizedBox(height: 16),
                    _ProductComparisonCard(
                      product: recommended,
                      isRecommended: true,
                      deltaText: rec.customerFeedbackDelta,
                    ),
                  ],
                ),

              const SizedBox(height: 36),

              // Feature-by-Feature Spec Comparison Table (C)
              Text(
                'Feature-by-Feature Verification Table',
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              AppCard(
                padding: EdgeInsets.zero,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 36,
                    headingRowColor: WidgetStateProperty.all(AppColors.darkGreen),
                    columns: [
                      DataColumn(
                        label: Text('Feature / Metric',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                      DataColumn(
                        label: Text('Original (${original.brand})',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                      DataColumn(
                        label: Text('Recommended (${recommended.brand})',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                      DataColumn(
                        label: Text('Evaluation Winner',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                    ],
                    rows: rec.specComparisons.map((spec) {
                      return DataRow(
                        cells: [
                          DataCell(Text(spec.featureName,
                              style: AppTypography.labelSmall.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreen))),
                          DataCell(Text(spec.originalValue, style: AppTypography.bodySmall)),
                          DataCell(Text(spec.recommendedValue,
                              style: AppTypography.bodySmall
                                  .copyWith(fontWeight: FontWeight.bold))),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: spec.winner == WinnerStatus.recommended
                                    ? AppColors.mossGreen.withValues(alpha: 0.2)
                                    : AppColors.backgroundBeige,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                spec.winner == WinnerStatus.recommended
                                    ? 'RECOMMENDED WINNER'
                                    : (spec.winner == WinnerStatus.original
                                        ? 'ORIGINAL WINNER'
                                        : 'EQUAL'),
                                style: AppTypography.monoLabel.copyWith(
                                  fontSize: 10,
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 36),

              // Recommendation Explanation & Trade-offs (B)
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _ExplanationBox(
                        title: 'Key Advantages of Recommended Product',
                        items: rec.keyAdvantages,
                        icon: Icons.check_circle_outline,
                        color: AppColors.mossGreen,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: _ExplanationBox(
                        title: 'Important Trade-offs to Consider',
                        items: rec.keyTradeOffs,
                        icon: Icons.error_outline,
                        color: AppColors.rosyBrown,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _ExplanationBox(
                      title: 'Key Advantages of Recommended Product',
                      items: rec.keyAdvantages,
                      icon: Icons.check_circle_outline,
                      color: AppColors.mossGreen,
                    ),
                    const SizedBox(height: 16),
                    _ExplanationBox(
                      title: 'Important Trade-offs to Consider',
                      items: rec.keyTradeOffs,
                      icon: Icons.error_outline,
                      color: AppColors.rosyBrown,
                    ),
                  ],
                ),

              const SizedBox(height: 36),

              // Bottom Action Bar
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 12,
                children: [
                  AppButton(
                    text: 'Return to Investigation Hub',
                    icon: Icons.arrow_back,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => context.go('/investigation'),
                  ),
                  AppButton(
                    text: 'Explore Overview Dashboard',
                    icon: Icons.dashboard,
                    variant: AppButtonVariant.primary,
                    onPressed: () => context.go('/overview'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProductComparisonCard extends StatelessWidget {
  final Product product;
  final bool isRecommended;
  final String? deltaText;

  const _ProductComparisonCard({
    required this.product,
    required this.isRecommended,
    this.deltaText,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      borderColor: isRecommended ? AppColors.mossGreen : AppColors.cardBorderLight,
      backgroundColor:
          isRecommended ? AppColors.surfaceLight : AppColors.backgroundBeige,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isRecommended ? AppColors.mossGreen : AppColors.cardBorderLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isRecommended ? 'RECOMMENDED ALTERNATIVE' : 'ORIGINALLY SEARCHED',
                  style: AppTypography.monoLabel.copyWith(
                    fontSize: 10,
                    color:
                        isRecommended ? AppColors.darkGreen : AppColors.textDarkMuted,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Color(0xFFD4A359), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${product.rating} (${product.reviewCount})',
                    style: AppTypography.monoLabel.copyWith(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: AppTypography.titleLarge.copyWith(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${product.brand} • ${product.price}',
            style: AppTypography.monoMetric.copyWith(
              fontSize: 22,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            product.shortDescription,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textDarkSecondary,
            ),
          ),
          if (deltaText != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.mossGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.trending_up, size: 16, color: AppColors.darkGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      deltaText!,
                      style: AppTypography.monoLabel.copyWith(
                        fontSize: 10,
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _ExplanationBox extends StatelessWidget {
  final String title;
  final List<String> items;
  final IconData icon;
  final Color color;

  const _ExplanationBox({
    required this.title,
    required this.items,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      borderColor: color.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: color == AppColors.rosyBrown
                    ? const Color(0xFF8C463D)
                    : AppColors.darkGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textDarkPrimary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
