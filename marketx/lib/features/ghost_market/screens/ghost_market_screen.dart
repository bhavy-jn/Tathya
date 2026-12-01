import 'dart:math' as math;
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

import '../../../data/models/ghost_market_model.dart';
import '../widgets/spec_comparison_bar_chart.dart';
import '../widgets/relationship_distribution_chart.dart';

class GhostMarketScreen extends ConsumerStatefulWidget {
  const GhostMarketScreen({super.key});

  @override
  ConsumerState<GhostMarketScreen> createState() => _GhostMarketScreenState();
}

class _GhostMarketScreenState extends ConsumerState<GhostMarketScreen> {
  String? _selectedNodeId;

  Color _getRelationshipColor(RelationshipType type) {
    switch (type) {
      case RelationshipType.exactMatch:
        return AppColors.rosyBrown;
      case RelationshipType.specificationSimilarity:
        return AppColors.midnightGreen;
      case RelationshipType.possibleRelationship:
        return AppColors.mossGreen;
      case RelationshipType.insufficientEvidence:
        return AppColors.textDarkMuted;
    }
  }

  String _getRelationshipTitle(RelationshipType type) {
    switch (type) {
      case RelationshipType.exactMatch:
        return 'EXACT ODM / REBADGE MATCH';
      case RelationshipType.specificationSimilarity:
        return 'STRONG SPEC SIMILARITY';
      case RelationshipType.possibleRelationship:
        return 'POSSIBLE RELATIONSHIP';
      case RelationshipType.insufficientEvidence:
        return 'INSUFFICIENT DATA';
    }
  }

  ProductRelationship? _resolveSelectedNode(GhostMarketAnalysis analysis) {
    if (_selectedNodeId == null) return null;
    for (final rel in analysis.relationships) {
      if (rel.id == _selectedNodeId) return rel;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final product = ref.watch(selectedProductProvider);
    final analysisAsync = ref.watch(ghostMarketAnalysisProvider(product.id));
    final isDesktop = ResponsiveLayout.isDesktop(context);

    final primarySpecSummary = product.specs.isNotEmpty
        ? '${product.specs.entries.first.key}: ${product.specs.entries.first.value}'
        : product.modelNumber;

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
                  'Failed to load GhostMarket graph',
                  style: AppTypography.titleMedium.copyWith(color: AppColors.darkGreen),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Retry',
                  onPressed: () => ref.invalidate(ghostMarketAnalysisProvider(product.id)),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (analysis) {
        final selectedNode = _resolveSelectedNode(analysis);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Banner & Overview (A)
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
                            color: AppColors.midnightGreen.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.mossGreen.withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            'ENGINE 02 • GHOSTMARKET MAPPER',
                            style: AppTypography.monoLabel.copyWith(
                              fontSize: 10,
                              color: AppColors.beige,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        Text(
                          '${analysis.relationships.length} Relationships Mapped',
                          style: AppTypography.monoLabel.copyWith(
                            color: AppColors.mossGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Product & OEM Relationship Architecture',
                      style: AppTypography.displayMedium.copyWith(
                        color: AppColors.beige,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Target Product: ${product.name} (${product.brand}) • Model ${product.modelNumber}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.mossGreen,
                      ),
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

                  final maxSimilarity = analysis.relationships.isNotEmpty
                      ? analysis.relationships.map((r) => r.similarityScore).reduce(math.max)
                      : 0.0;
                  final exactMatches = analysis.relationships
                      .where((r) => r.type == RelationshipType.exactMatch)
                      .length;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: kpiWidth,
                        child: KpiSummaryCard(
                          title: 'Mapped Candidates',
                          value: '${analysis.relationships.length}',
                          subtitle: 'Hardware relationship candidates',
                          icon: Icons.hub_outlined,
                          accentColor: AppColors.midnightGreen,
                          badgeText: 'INDEXED',
                        ),
                      ),
                      SizedBox(
                        width: kpiWidth,
                        child: KpiSummaryCard(
                          title: 'Highest Similarity',
                          value: '${maxSimilarity.toStringAsFixed(1)}%',
                          subtitle: 'Hardware architecture overlap',
                          icon: Icons.score_outlined,
                          accentColor: AppColors.mossGreen,
                          badgeText: 'SPEC MATCH',
                        ),
                      ),
                      SizedBox(
                        width: kpiWidth,
                        child: KpiSummaryCard(
                          title: 'Exact OEM Rebadges',
                          value: '$exactMatches',
                          subtitle: 'Verified regulatory/teardown proof',
                          icon: Icons.verified_outlined,
                          accentColor: exactMatches > 0 ? AppColors.rosyBrown : AppColors.mossGreen,
                          badgeText: 'OEM AUDIT',
                        ),
                      ),
                      SizedBox(
                        width: kpiWidth,
                        child: KpiSummaryCard(
                          title: 'Central Model ID',
                          value: product.modelNumber,
                          subtitle: 'Audited target product platform',
                          icon: Icons.memory_outlined,
                          accentColor: AppColors.darkGreen,
                          badgeText: 'TARGET',
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              // Interactive Product Relationship Canvas / Graph (B & C)
              Text(
                'Interactive Product Relationship Graph',
                style: AppTypography.titleLarge.copyWith(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Click any peripheral node to inspect technical matching reasons, similarity breakdown, and verified manufacturer evidence.',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textDarkMuted,
                ),
              ),
              const SizedBox(height: 16),

              AppCard(
                padding: const EdgeInsets.all(24),
                backgroundColor: AppColors.surfaceLight,
                child: Column(
                  children: [
                    SizedBox(
                      height: isDesktop ? 360 : 320,
                      child: CustomGraphView(
                        centralProductName: product.name,
                        centralBrand: product.brand,
                        relationships: analysis.relationships,
                        selectedNode: selectedNode,
                        colorForType: _getRelationshipColor,
                        onNodeTap: (rel) {
                          setState(() {
                            _selectedNodeId = rel.id;
                          });
                        },
                      ),
                    ),
                    const Divider(),
                    const SizedBox(height: 10),

                    // Relationship Type Legend
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _LegendChip(
                          label: 'Exact Model / OEM Rebadge (95%+)',
                          color: AppColors.rosyBrown,
                        ),
                        _LegendChip(
                          label: 'Specification Similarity (85%+)',
                          color: AppColors.midnightGreen,
                        ),
                        _LegendChip(
                          label: 'Possible Relationship (70%+)',
                          color: AppColors.mossGreen,
                        ),
                        _LegendChip(
                          label: 'Insufficient Evidence (<65%)',
                          color: AppColors.textDarkMuted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Visualizations: Spec Comparison Bar Chart & Relationship Tier Donut Chart
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SpecComparisonBarChart(
                        centralProduct: product,
                        relationships: analysis.relationships,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: RelationshipDistributionChart(
                        relationships: analysis.relationships,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    SpecComparisonBarChart(
                      centralProduct: product,
                      relationships: analysis.relationships,
                    ),
                    const SizedBox(height: 16),
                    RelationshipDistributionChart(
                      relationships: analysis.relationships,
                    ),
                  ],
                ),

              const SizedBox(height: 24),

              // Selected Node Details & Matching Reasons (D)
              if (selectedNode != null) ...[
                AppCard(
                  key: ValueKey('detail_${selectedNode.id}'),
                  padding: const EdgeInsets.all(24),
                  borderColor: _getRelationshipColor(selectedNode.type),
                  backgroundColor: AppColors.backgroundBeige,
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
                              color: _getRelationshipColor(selectedNode.type)
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _getRelationshipTitle(selectedNode.type),
                              style: AppTypography.monoLabel.copyWith(
                                fontSize: 10,
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            'Similarity: ${selectedNode.similarityScore}%',
                            style: AppTypography.monoMetric.copyWith(
                              fontSize: 18,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        selectedNode.targetProductName,
                        style: AppTypography.titleLarge.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Brand: ${selectedNode.targetBrand} • Price: ${selectedNode.targetPrice}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textDarkSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Manufacturer & Verification Status:',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedNode.oemManufacturerInfo,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.midnightGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Supporting Evidence & Matching Reasons:',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...selectedNode.matchingReasons.map((reason) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2.0),
                                child: Icon(Icons.check_circle,
                                    size: 14, color: AppColors.mossGreen),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  reason,
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textDarkPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ).animate().fadeIn(duration: 250.ms),
                const SizedBox(height: 32),
              ] else ...[
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  backgroundColor: AppColors.backgroundBeige,
                  borderColor: AppColors.cardBorderLight,
                  enableHover: false,
                  child: Row(
                    children: [
                      const Icon(Icons.touch_app_outlined,
                          size: 20, color: AppColors.midnightGreen),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Select any connected node in the graph above or click a row below to inspect evidence-backed similarity reasons.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textDarkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],

              // Product Comparison Table (E)
              Text(
                'Cross-Brand Product Specification & OEM Matrix',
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
                    columnSpacing: 28,
                    showCheckboxColumn: false,
                    headingRowColor: WidgetStateProperty.all(AppColors.darkGreen),
                    columns: [
                      DataColumn(
                        label: Text('Product Name',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                      DataColumn(
                        label: Text('Brand',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                      DataColumn(
                        label: Text('Price',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                      DataColumn(
                        label: Text('Relationship Type',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                      DataColumn(
                        label: Text('Similarity',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                      DataColumn(
                        label: Text('Primary Hardware / Spec',
                            style: AppTypography.labelMedium.copyWith(
                                color: AppColors.beige, fontWeight: FontWeight.bold)),
                      ),
                    ],
                    rows: [
                      // Central row
                      DataRow(
                        cells: [
                          DataCell(Text('${product.name} (Target)',
                              style: AppTypography.labelSmall.copyWith(
                                  fontWeight: FontWeight.bold, color: AppColors.darkGreen))),
                          DataCell(Text(product.brand, style: AppTypography.bodySmall)),
                          DataCell(Text(product.price,
                              style: AppTypography.monoLabel
                                  .copyWith(color: AppColors.darkGreen))),
                          DataCell(Text('CENTRAL AUDIT',
                              style: AppTypography.monoLabel.copyWith(
                                  color: AppColors.mossGreen, fontWeight: FontWeight.bold))),
                          DataCell(Text('100.0%',
                              style:
                                  AppTypography.monoLabel.copyWith(fontWeight: FontWeight.bold))),
                          DataCell(Text(primarySpecSummary, style: AppTypography.bodySmall)),
                        ],
                      ),
                      // Connected rows
                      ...analysis.relationships.map((rel) {
                        final isSelected = selectedNode?.id == rel.id;
                        final specText = rel.targetSpecs.isNotEmpty
                            ? '${rel.targetSpecs.entries.first.key}: ${rel.targetSpecs.entries.first.value}'
                            : 'See detail panel';

                        return DataRow(
                          selected: isSelected,
                          color: isSelected
                              ? WidgetStateProperty.all(
                                  AppColors.mossGreen.withValues(alpha: 0.14))
                              : null,
                          onSelectChanged: (_) {
                            setState(() => _selectedNodeId = rel.id);
                          },
                          cells: [
                            DataCell(Text(rel.targetProductName,
                                style: AppTypography.bodySmall
                                    .copyWith(fontWeight: FontWeight.bold))),
                            DataCell(Text(rel.targetBrand, style: AppTypography.bodySmall)),
                            DataCell(Text(rel.targetPrice,
                                style: AppTypography.monoLabel
                                    .copyWith(color: AppColors.darkGreen))),
                            DataCell(
                              Text(
                                _getRelationshipTitle(rel.type),
                                style: AppTypography.monoLabel.copyWith(
                                  fontSize: 10,
                                  color: _getRelationshipColor(rel.type),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            DataCell(Text('${rel.similarityScore}%',
                                style:
                                    AppTypography.monoLabel.copyWith(fontWeight: FontWeight.bold))),
                            DataCell(Text(specText, style: AppTypography.bodySmall)),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CustomGraphView extends StatelessWidget {
  final String centralProductName;
  final String centralBrand;
  final List<ProductRelationship> relationships;
  final ProductRelationship? selectedNode;
  final Color Function(RelationshipType) colorForType;
  final ValueChanged<ProductRelationship> onNodeTap;

  const CustomGraphView({
    super.key,
    required this.centralProductName,
    required this.centralBrand,
    required this.relationships,
    required this.selectedNode,
    required this.colorForType,
    required this.onNodeTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final isCompact = maxW < 520;

        final centralW = isCompact ? 112.0 : 136.0;
        final centralH = isCompact ? 64.0 : 72.0;
        final nodeW = isCompact ? 116.0 : 146.0;
        final nodeH = isCompact ? 66.0 : 76.0;

        final center = Offset(maxW / 2, maxH / 2);
        final radiusX = math.max(95.0, (maxW - nodeW) * 0.36);
        final radiusY = math.max(80.0, (maxH - nodeH) * 0.36);

        final nodeOffsets = <Offset>[];
        for (int i = 0; i < relationships.length; i++) {
          final angle = (i * 2 * math.pi / relationships.length) - (math.pi / 2);
          final rawX = center.dx + radiusX * math.cos(angle);
          final rawY = center.dy + radiusY * math.sin(angle);
          final minX = nodeW / 2 + 4.0;
          final maxX = math.max(minX, maxW - nodeW / 2 - 4.0);
          final minY = nodeH / 2 + 4.0;
          final maxY = math.max(minY, maxH - nodeH / 2 - 4.0);
          final clampedX = rawX.clamp(minX, maxX).toDouble();
          final clampedY = rawY.clamp(minY, maxY).toDouble();
          nodeOffsets.add(Offset(clampedX, clampedY));
        }

        final edgeColors = relationships.map((r) => colorForType(r.type)).toList();
        final selectedIndex = selectedNode == null
            ? -1
            : relationships.indexWhere((r) => r.id == selectedNode!.id);

        return Stack(
          children: [
            // Canvas Lines
            CustomPaint(
              size: Size(maxW, maxH),
              painter: _GraphPainter(
                center: center,
                nodeOffsets: nodeOffsets,
                edgeColors: edgeColors,
                selectedIndex: selectedIndex,
              ),
            ),

            // Central Node
            Positioned(
              left: center.dx - centralW / 2,
              top: center.dy - centralH / 2,
              child: Container(
                width: centralW,
                height: centralH,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.mossGreen, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.mossGreen.withValues(alpha: 0.3),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      centralProductName,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.beige,
                        fontWeight: FontWeight.bold,
                        fontSize: isCompact ? 10 : 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'TARGET AUDIT',
                      style: AppTypography.monoLabel.copyWith(
                        fontSize: 9,
                        color: AppColors.mossGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Peripheral Connected Nodes
            ...relationships.asMap().entries.map((entry) {
              final index = entry.key;
              final rel = entry.value;
              final pos = nodeOffsets[index];
              final isSelected = selectedNode?.id == rel.id;
              final typeColor = colorForType(rel.type);

              return Positioned(
                left: pos.dx - nodeW / 2,
                top: pos.dy - nodeH / 2,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    key: ValueKey('graph_node_${rel.id}'),
                    onTap: () => onNodeTap(rel),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: nodeW,
                      height: nodeH,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.surfaceBeigeLight
                            : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppColors.darkGreen : typeColor,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (isSelected ? typeColor : AppColors.darkGreen)
                                .withValues(alpha: isSelected ? 0.25 : 0.1),
                            blurRadius: isSelected ? 14 : 4,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            rel.targetProductName,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.darkGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: isCompact ? 10 : 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: typeColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${rel.similarityScore}% Match',
                              style: AppTypography.monoLabel.copyWith(
                                fontSize: 9,
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _GraphPainter extends CustomPainter {
  final Offset center;
  final List<Offset> nodeOffsets;
  final List<Color> edgeColors;
  final int selectedIndex;

  _GraphPainter({
    required this.center,
    required this.nodeOffsets,
    required this.edgeColors,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < nodeOffsets.length; i++) {
      final isSelected = i == selectedIndex;
      final linePaint = Paint()
        ..color = edgeColors[i].withValues(alpha: isSelected ? 0.95 : 0.45)
        ..strokeWidth = isSelected ? 3.0 : 1.8
        ..style = PaintingStyle.stroke;

      canvas.drawLine(center, nodeOffsets[i], linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) {
    return oldDelegate.center != center ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.nodeOffsets.length != nodeOffsets.length;
  }
}

class _LegendChip extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textDarkPrimary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
