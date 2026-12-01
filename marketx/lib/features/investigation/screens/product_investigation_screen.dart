import 'dart:async';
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
import '../../../core/widgets/app_search_input.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/product_model.dart';

class ProductInvestigationScreen extends ConsumerStatefulWidget {
  final String? initialQuery;

  const ProductInvestigationScreen({
    super.key,
    this.initialQuery,
  });

  @override
  ConsumerState<ProductInvestigationScreen> createState() =>
      _ProductInvestigationScreenState();
}

class _ProductInvestigationScreenState
    extends ConsumerState<ProductInvestigationScreen> {
  late TextEditingController _searchController;
  Timer? _simulationTimer;

  @override
  void initState() {
    super.initState();
    _searchController =
        TextEditingController(text: widget.initialQuery ?? '');
  }

  @override
  void dispose() {
    _searchController.dispose();
    _simulationTimer?.cancel();
    super.dispose();
  }

  String _formatInvestigationId(String productId) {
    final digits = productId.hashCode.abs().toString().padLeft(4, '0');
    return 'MX-INV-2026-${digits.substring(0, 4)}';
  }

  void _runInvestigationSimulation(Product product) {
    startUnifiedInvestigation(ref, product.name, productOverride: product);
    ref.read(investigationProgressProvider.notifier).state = 0.05;
    ref.read(investigationStatusProvider.notifier).state = 'analyzing_claim_gap';

    _simulationTimer?.cancel();

    int step = 0;
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 350), (timer) {
      step++;
      double currentProgress = (step * 0.12).clamp(0.0, 1.0);
      ref.read(investigationProgressProvider.notifier).state = currentProgress;

      if (currentProgress < 0.35) {
        ref.read(investigationStatusProvider.notifier).state =
            'analyzing_claim_gap';
      } else if (currentProgress < 0.70) {
        ref.read(investigationStatusProvider.notifier).state =
            'analyzing_ghost_market';
      } else if (currentProgress < 0.95) {
        ref.read(investigationStatusProvider.notifier).state =
            'analyzing_demand_ghost';
      } else {
        ref.read(investigationStatusProvider.notifier).state = 'completed';
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final intelRepo = ref.watch(intelligenceRepositoryProvider);
    final selectedProduct = ref.watch(selectedProductProvider);
    final progress = ref.watch(investigationProgressProvider);
    final status = ref.watch(investigationStatusProvider);

    final filteredProducts =
        intelRepo.searchProducts(_searchController.text);
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Search Banner
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.search, color: AppColors.beige, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Product Investigation Hub',
                        style: AppTypography.displayMedium.copyWith(
                          color: AppColors.beige,
                          fontSize: 26,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Select any target product to execute automated ClaimGap verification, GhostMarket relationship mapping, and DemandGhost market analysis.',
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.mossGreen,
                  ),
                ),
                const SizedBox(height: 24),
                AppSearchInput(
                  controller: _searchController,
                  hintText: 'Search by product name, brand or category (e.g., Wireless earbuds under ₹3,000)...',
                  primaryButtonText: 'Investigate Product',
                  showSecondaryButton: false,
                  onSubmitted: (val) {
                    if (val.trim().isNotEmpty) {
                      final targetProduct = startUnifiedInvestigation(ref, val);
                      _runInvestigationSimulation(targetProduct);
                    }
                    setState(() {});
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Active Investigation Progress Console
          AppCard(
            padding: const EdgeInsets.all(24),
            backgroundColor: AppColors.surfaceLight,
            borderColor: status == 'completed'
                ? AppColors.mossGreen
                : AppColors.rosyBrown,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: AppColors.mossGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'ACTIVE INVESTIGATION CONSOLE',
                          style: AppTypography.monoLabel.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        Text(
                          'ID: ${_formatInvestigationId(selectedProduct.id)}',
                          style: AppTypography.monoLabel.copyWith(
                            color: AppColors.textDarkMuted,
                            fontSize: 11,
                          ),
                        ),
                        StatusBadge(
                          status: status == 'completed'
                              ? 'Verified'
                              : 'Engine Analyzing',
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 14,
                  runSpacing: 12,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.darkGreen,
                          child: const Icon(
                            Icons.smartphone,
                            color: AppColors.beige,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedProduct.name,
                                style: AppTypography.titleMedium.copyWith(
                                  color: AppColors.darkGreen,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${selectedProduct.brand} • ${selectedProduct.price} • Model ${selectedProduct.modelNumber}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textDarkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppButton(
                      text: status == 'completed'
                          ? 'Re-run Investigation'
                          : 'Processing...',
                      variant: AppButtonVariant.primary,
                      height: 40,
                      onPressed: () =>
                          _runInvestigationSimulation(selectedProduct),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Linear Progress Indicator
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: AppColors.cardBorderLight,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      status == 'completed'
                          ? AppColors.mossGreen
                          : AppColors.rosyBrown,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Three Engine Step Indicators
                Row(
                  children: [
                    Expanded(
                      child: _EngineStepBadge(
                        engineName: '01. ClaimGap',
                        statusText: progress >= 0.35
                            ? 'Claims Verified'
                            : (status == 'analyzing_claim_gap'
                                ? 'Analyzing Evidence...'
                                : 'Queued'),
                        isDone: progress >= 0.35,
                        isActive: status == 'analyzing_claim_gap',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EngineStepBadge(
                        engineName: '02. GhostMarket',
                        statusText: progress >= 0.70
                            ? 'OEM Mapped'
                            : (status == 'analyzing_ghost_market'
                                ? 'Mapping Networks...'
                                : 'Queued'),
                        isDone: progress >= 0.70,
                        isActive: status == 'analyzing_ghost_market',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EngineStepBadge(
                        engineName: '03. DemandGhost',
                        statusText: progress >= 1.0
                            ? 'Gaps Identified'
                            : (status == 'analyzing_demand_ghost'
                                ? 'Clustering Needs...'
                                : 'Queued'),
                        isDone: progress >= 1.0,
                        isActive: status == 'analyzing_demand_ghost',
                      ),
                    ),
                  ],
                ),

                if (status == 'completed') ...[
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    'INVESTIGATION RESULTS READY — NAVIGATE TO ENGINE REPORTS:',
                    style: AppTypography.monoLabel.copyWith(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      AppButton(
                        text: 'View ClaimGap Report',
                        icon: Icons.assignment_late_outlined,
                        variant: AppButtonVariant.primary,
                        height: 42,
                        onPressed: () => context.go('/claim-gap'),
                      ),
                      AppButton(
                        text: 'View GhostMarket Graph',
                        icon: Icons.hub_outlined,
                        variant: AppButtonVariant.secondary,
                        height: 42,
                        onPressed: () => context.go('/ghost-market'),
                      ),
                      AppButton(
                        text: 'View DemandGhost Radar',
                        icon: Icons.radar_outlined,
                        variant: AppButtonVariant.secondary,
                        height: 42,
                        onPressed: () => context.go('/demand-ghost'),
                      ),
                      AppButton(
                        text: 'Our Recommendation',
                        icon: Icons.verified_user_outlined,
                        variant: AppButtonVariant.dark,
                        height: 42,
                        onPressed: () => context.go('/recommendation'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 36),

          // Product Discovery Catalog Grid
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(
                'Target Product Catalog (${filteredProducts.length})',
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Click any card to select & investigate',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textDarkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 3 : (MediaQuery.of(context).size.width > 650 ? 2 : 1),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              mainAxisExtent: 310,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              final prod = filteredProducts[index];
              final isSelected = prod.id == selectedProduct.id;

              return AppCard(
                key: ValueKey('product_card_${prod.id}'),
                onTap: () => _runInvestigationSimulation(prod),
                borderColor: isSelected ? AppColors.mossGreen : AppColors.cardBorderLight,
                backgroundColor: isSelected ? AppColors.surfaceBeigeLight.withValues(alpha: 0.4) : AppColors.surfaceLight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.mossGreen.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            prod.brand,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.darkGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Color(0xFFD4A359), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              '${prod.rating} (${prod.reviewCount})',
                              style: AppTypography.monoLabel.copyWith(
                                fontSize: 11,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      prod.name,
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      prod.price,
                      style: AppTypography.monoMetric.copyWith(
                        fontSize: 20,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      prod.shortDescription,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textDarkSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isSelected ? 'CURRENTLY SELECTED' : 'SELECT TO INVESTIGATE',
                          style: AppTypography.monoLabel.copyWith(
                            fontSize: 10,
                            color: isSelected ? AppColors.darkGreen : AppColors.mossGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(
                          isSelected ? Icons.check_circle : Icons.arrow_forward_rounded,
                          size: 18,
                          color: isSelected ? AppColors.darkGreen : AppColors.mossGreen,
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (index * 80).ms, duration: 350.ms);
            },
          ),
        ],
      ),
    );
  }
}

class _EngineStepBadge extends StatelessWidget {
  final String engineName;
  final String statusText;
  final bool isDone;
  final bool isActive;

  const _EngineStepBadge({
    required this.engineName,
    required this.statusText,
    required this.isDone,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = isDone
        ? AppColors.mossGreen.withValues(alpha: 0.18)
        : (isActive ? AppColors.rosyBrown.withValues(alpha: 0.2) : AppColors.backgroundBeige);
    Color fg = isDone
        ? AppColors.darkGreen
        : (isActive ? const Color(0xFF8C463D) : AppColors.textDarkMuted);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                engineName,
                style: AppTypography.monoLabel.copyWith(
                  fontSize: 10,
                  color: fg,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isDone)
                const Icon(Icons.check_circle, size: 14, color: AppColors.darkGreen)
              else if (isActive)
                const SizedBox(
                  width: 10,
                  height: 10,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            statusText,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 10,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
