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
import '../widgets/problem_intensity_heatmap.dart';
import '../widgets/category_distribution_chart.dart';
import '../widgets/opportunity_confidence_widget.dart';

class DemandGhostScreen extends ConsumerStatefulWidget {
  const DemandGhostScreen({super.key});

  @override
  ConsumerState<DemandGhostScreen> createState() => _DemandGhostScreenState();
}

class _DemandGhostScreenState extends ConsumerState<DemandGhostScreen> {
  late TextEditingController _categoryController;
  late TextEditingController _problemController;
  late TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _categoryController =
        TextEditingController(text: ref.read(demandCategoryQueryProvider));
    _problemController =
        TextEditingController(text: ref.read(demandProblemQueryProvider));
    _locationController =
        TextEditingController(text: ref.read(demandLocationQueryProvider));
  }

  @override
  void dispose() {
    _categoryController.dispose();
    _problemController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _applySearch() {
    ref.read(demandCategoryQueryProvider.notifier).state =
        _categoryController.text.trim();
    ref.read(demandProblemQueryProvider.notifier).state =
        _problemController.text.trim();
    ref.read(demandLocationQueryProvider.notifier).state =
        _locationController.text.trim();
  }

  @override
  Widget build(BuildContext context) {
    final categoryQuery = ref.watch(demandCategoryQueryProvider);
    final problemQuery = ref.watch(demandProblemQueryProvider);
    final locationQuery = ref.watch(demandLocationQueryProvider);

    final demandQuery = DemandQuery(
      category: categoryQuery,
      problem: problemQuery,
      location: locationQuery,
    );

    final analysisAsync = ref.watch(demandGhostAnalysisProvider(demandQuery));
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final screenWidth = MediaQuery.of(context).size.width;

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
                  'Failed to load DemandGhost signals',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.darkGreen),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Retry',
                  onPressed: () =>
                      ref.invalidate(demandGhostAnalysisProvider(demandQuery)),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (analysis) {
        final totalClusterQuotes = analysis.clusters.fold<int>(
          0,
          (sum, c) => sum + c.sourceCount,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Search Banner (A)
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
                      runSpacing: 8,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.mossGreen.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: AppColors.mossGreen.withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            'ENGINE 03 • DEMANDGHOST RADAR',
                            style: AppTypography.monoLabel.copyWith(
                              fontSize: 10,
                              color: AppColors.beige,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        Text(
                          '${analysis.opportunities.length} Opportunity Signals Mapped',
                          style: AppTypography.monoLabel.copyWith(
                            color: AppColors.mossGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Discover Unmet Market Opportunities',
                      style: AppTypography.displayMedium.copyWith(
                        color: AppColors.beige,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Aggregate recurring customer problems, unfulfilled feature requests, and product whitespace signals across categories.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.mossGreen,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Inputs Row
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: _DemandInputField(
                              key: const ValueKey('demand_category_input'),
                              label: 'Product Category',
                              hint: 'e.g., Gaming Laptops, Smartwatches',
                              controller: _categoryController,
                              onSubmitted: (_) => _applySearch(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DemandInputField(
                              key: const ValueKey('demand_problem_input'),
                              label: 'Customer Problem Signal',
                              hint: 'e.g., Thermal throttling, GPS',
                              controller: _problemController,
                              onSubmitted: (_) => _applySearch(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DemandInputField(
                              key: const ValueKey('demand_location_input'),
                              label: 'Region Filter (Optional)',
                              hint: 'e.g., India, Global',
                              controller: _locationController,
                              onSubmitted: (_) => _applySearch(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          AppButton(
                            key: const ValueKey('discover_demand_button'),
                            text: 'Discover Demand',
                            icon: Icons.radar_outlined,
                            variant: AppButtonVariant.primary,
                            height: 48,
                            onPressed: _applySearch,
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          _DemandInputField(
                            key: const ValueKey('demand_category_input'),
                            label: 'Product Category',
                            hint: 'e.g., Gaming Laptops, Smartwatches',
                            controller: _categoryController,
                            onSubmitted: (_) => _applySearch(),
                          ),
                          const SizedBox(height: 10),
                          _DemandInputField(
                            key: const ValueKey('demand_problem_input'),
                            label: 'Customer Problem Signal',
                            hint: 'e.g., Thermal throttling, GPS',
                            controller: _problemController,
                            onSubmitted: (_) => _applySearch(),
                          ),
                          const SizedBox(height: 10),
                          _DemandInputField(
                            key: const ValueKey('demand_location_input'),
                            label: 'Region Filter (Optional)',
                            hint: 'e.g., India, Global',
                            controller: _locationController,
                            onSubmitted: (_) => _applySearch(),
                          ),
                          const SizedBox(height: 14),
                          AppButton(
                            key: const ValueKey('discover_demand_button'),
                            text: 'Discover Demand',
                            icon: Icons.radar_outlined,
                            variant: AppButtonVariant.primary,
                            width: double.infinity,
                            onPressed: _applySearch,
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              if (analysis.filterSummary != null) ...[
                const SizedBox(height: 16),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  backgroundColor: AppColors.surfaceBeigeLight.withValues(alpha: 0.55),
                  borderColor: AppColors.mossGreen.withValues(alpha: 0.4),
                  enableHover: false,
                  child: Row(
                    children: [
                      const Icon(Icons.filter_alt_outlined,
                          size: 18, color: AppColors.darkGreen),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${analysis.category} • ${analysis.filterSummary!}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // KPI Summary Row
              LayoutBuilder(
                builder: (context, constraints) {
                  final kpiWidth = constraints.maxWidth > 900
                      ? (constraints.maxWidth - 36) / 4
                      : (constraints.maxWidth > 600 ? (constraints.maxWidth - 12) / 2 : constraints.maxWidth);

                  final totalQuotes = analysis.clusters.fold(0, (sum, c) => sum + c.sourceCount);
                  final criticalOpps = analysis.opportunities
                      .where((o) => o.opportunityLevel == 'Critical')
                      .length;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: kpiWidth,
                        child: KpiSummaryCard(
                          title: 'Signal Discussion Volume',
                          value: '$totalQuotes',
                          subtitle: 'Aggregated review & quote mentions',
                          icon: Icons.forum_outlined,
                          accentColor: AppColors.mossGreen,
                          badgeText: 'PUBLIC MENTIONS',
                        ),
                      ),
                      SizedBox(
                        width: kpiWidth,
                        child: KpiSummaryCard(
                          title: 'Active Demand Clusters',
                          value: '${analysis.clusters.length}',
                          subtitle: 'Grouped customer pain points',
                          icon: Icons.bubble_chart_outlined,
                          accentColor: AppColors.midnightGreen,
                          badgeText: 'CLUSTERED',
                        ),
                      ),
                      SizedBox(
                        width: kpiWidth,
                        child: KpiSummaryCard(
                          title: 'Market Opportunities',
                          value: '${analysis.opportunities.length}',
                          subtitle: '$criticalOpps critical product gaps',
                          icon: Icons.radar_outlined,
                          accentColor: criticalOpps > 0 ? AppColors.rosyBrown : AppColors.mossGreen,
                          badgeText: 'PRODUCT GAPS',
                        ),
                      ),
                      SizedBox(
                        width: kpiWidth,
                        child: KpiSummaryCard(
                          title: 'Monitored Category',
                          value: analysis.category,
                          subtitle: 'Active intelligence domain',
                          icon: Icons.category_outlined,
                          accentColor: AppColors.darkGreen,
                          badgeText: 'DOMAIN',
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              // 5 Discovery Result Pillar Cards (B)
              Text(
                'Market Intelligence Signal Syntheses (${analysis.category})',
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 3 : (screenWidth > 700 ? 2 : 1),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 190,
                ),
                children: [
                  _PillarCard(
                    title: '1. Recurring Customer Problems',
                    items: analysis.recurringProblems,
                    icon: Icons.warning_amber_rounded,
                    color: AppColors.rosyBrown,
                  ),
                  _PillarCard(
                    title: '2. Frequently Requested Features',
                    items: analysis.requestedFeatures,
                    icon: Icons.add_circle_outline,
                    color: AppColors.mossGreen,
                  ),
                  _PillarCard(
                    title: '3. Unmet Customer Needs',
                    items: analysis.unmetNeeds,
                    icon: Icons.lightbulb_outline,
                    color: AppColors.midnightGreen,
                  ),
                  _PillarCard(
                    title: '4. Existing Product Limitations',
                    items: analysis.existingLimitations,
                    icon: Icons.block_outlined,
                    color: AppColors.darkGreen,
                  ),
                  _PillarCard(
                    title: '5. High-Velocity Opportunities',
                    items: analysis.opportunities.map((o) => o.title).toList(),
                    icon: Icons.trending_up_rounded,
                    color: AppColors.mossGreen,
                  ),
                ],
              ),

              const SizedBox(height: 36),

              // Demand Clusters (C)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 6,
                children: [
                  Text(
                    'Aggregated Demand Clusters (${analysis.clusters.length})',
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Grouped from $totalClusterQuotes distinct customer quotes',
                    style: AppTypography.monoLabel.copyWith(
                      color: AppColors.textDarkMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              ...analysis.clusters.asMap().entries.map((entry) {
                final index = entry.key;
                final cluster = entry.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: AppCard(
                    padding: const EdgeInsets.all(24),
                    borderColor: AppColors.mossGreen.withValues(alpha: 0.4),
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.mossGreen.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                cluster.category.toUpperCase(),
                                style: AppTypography.monoLabel.copyWith(
                                  fontSize: 10,
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${cluster.sourceCount} Signal Quotes',
                              style: AppTypography.monoLabel.copyWith(
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          cluster.clusterName,
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cluster.explanation,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textDarkSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Representative Customer Voice:',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...cluster.exampleRequests.map((req) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4.0),
                            child: Text(
                              '"$req"',
                              style: AppTypography.bodySmall.copyWith(
                                fontStyle: FontStyle.italic,
                                color: AppColors.textDarkPrimary,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ).animate().fadeIn(delay: (index * 100).ms, duration: 350.ms),
                );
              }),

              const SizedBox(height: 24),

              // Problem Intensity Heatmap & Category Distribution Visualization
              ProblemIntensityHeatmap(analysis: analysis),
              const SizedBox(height: 24),
              CategoryDistributionChart(analysis: analysis),

              const SizedBox(height: 24),

              // Opportunity Potential Level & Signal Volume Visualization
              OpportunityConfidenceWidget(opportunities: analysis.opportunities),

              const SizedBox(height: 36),

              // Opportunity Cards (D & E)
              Text(
                'Commercial Market Opportunity Cards',
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              ...analysis.opportunities.map((opp) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: AppCard(
                    padding: const EdgeInsets.all(24),
                    backgroundColor: AppColors.surfaceLight,
                    borderColor: AppColors.mossGreen,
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.rosyBrown.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'OPPORTUNITY LEVEL: ${opp.opportunityLevel.toUpperCase()}',
                                style: AppTypography.monoLabel.copyWith(
                                  fontSize: 10,
                                  color: const Color(0xFF8C463D),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              '${opp.sourceCount} Evidence Quotes',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textDarkMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          opp.title,
                          style: AppTypography.titleLarge.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Problem: ${opp.problemDescription}',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textDarkSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Customer Need: ${opp.customerNeed}',
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundBeige,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.cardBorderLight),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.verified,
                                  color: AppColors.mossGreen, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'RECOMMENDED SOLUTION DIRECTION',
                                      style: AppTypography.monoLabel.copyWith(
                                        fontSize: 10,
                                        color: AppColors.darkGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      opp.potentialSolution,
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: AppColors.textDarkPrimary,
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
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _DemandInputField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String>? onSubmitted;

  const _DemandInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.monoLabel.copyWith(
            fontSize: 9,
            color: AppColors.mossGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          onSubmitted: onSubmitted,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textDarkPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.bodySmall.copyWith(color: AppColors.textDarkMuted),
            fillColor: AppColors.surfaceLight,
            filled: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _PillarCard extends StatelessWidget {
  final String title;
  final List<String> items;
  final IconData icon;
  final Color color;

  const _PillarCard({
    required this.title,
    required this.items,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      borderColor: color.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: color == AppColors.rosyBrown
                    ? const Color(0xFF8C463D)
                    : AppColors.darkGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.take(3).map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textDarkSecondary,
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
