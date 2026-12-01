import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/investigation_model.dart';
import 'investigation_detail_dialog.dart';

class RecentInvestigationsSection extends ConsumerWidget {
  const RecentInvestigationsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(recentInvestigationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'INTELLIGENCE LOG',
                  style: AppTypography.monoLabel.copyWith(
                    color: AppColors.mossGreen,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Recent Product Investigations',
                  style: AppTypography.titleLarge.copyWith(
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
            Text(
              '${records.length} Records Verified',
              style: AppTypography.monoLabel.copyWith(
                color: AppColors.textDarkMuted,
                fontSize: 11,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: records.asMap().entries.map((entry) {
              final index = entry.key;
              final record = entry.value;
              final isLast = index == records.length - 1;

              return Column(
                children: [
                  _InvestigationRecordTile(
                    record: record,
                    onTap: () {
                      restoreInvestigationRecord(ref, record);
                      showDialog(
                        context: context,
                        builder: (context) => InvestigationDetailDialog(record: record),
                      );
                    },
                  ).animate().fadeIn(delay: (index * 80).ms, duration: 350.ms),
                  if (!isLast) const Divider(height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _InvestigationRecordTile extends StatefulWidget {
  final InvestigationRecord record;
  final VoidCallback onTap;

  const _InvestigationRecordTile({
    required this.record,
    required this.onTap,
  });

  @override
  State<_InvestigationRecordTile> createState() => _InvestigationRecordTileState();
}

class _InvestigationRecordTileState extends State<_InvestigationRecordTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          color: _isHovered
              ? AppColors.mossGreen.withValues(alpha: 0.08)
              : AppColors.surfaceLight,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.find_in_page_outlined,
                  color: AppColors.beige,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.record.query,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.record.category,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textDarkMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (width > 900) ...[
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Text(
                    widget.record.date,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textDarkSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.analytics_outlined,
                        size: 14,
                        color: AppColors.midnightGreen,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${widget.record.findingsCount} signals',
                          style: AppTypography.monoLabel.copyWith(
                            fontSize: 11,
                            color: AppColors.darkGreen,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(width: 8),
              StatusBadge(status: widget.record.status),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textDarkMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
