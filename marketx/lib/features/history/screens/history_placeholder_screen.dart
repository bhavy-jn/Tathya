import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../data/models/investigation_model.dart';
import '../../overview/widgets/investigation_detail_dialog.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _search = '';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(recentInvestigationsProvider);

    final filtered = records.where((record) {
      final matchesSearch =
          record.query.toLowerCase().contains(_search.toLowerCase()) ||
              record.category.toLowerCase().contains(_search.toLowerCase());

      final matchesFilter = switch (_filter) {
        'Completed' =>
        record.status.toLowerCase().contains('completed') ||
            record.status.toLowerCase().contains('verified'),
        'Processing' => record.status.toLowerCase().contains('analyzing'),
        'Failed' => record.status.toLowerCase().contains('failed'),
        _ => true,
      };

      return matchesSearch && matchesFilter;
    }).toList();

    final completed = records.where((r) =>
    r.status.toLowerCase().contains('completed') ||
        r.status.toLowerCase().contains('verified')).length;

    final processing = records.where((r) =>
        r.status.toLowerCase().contains('analyzing')).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context),
          const SizedBox(height: 26),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 850 ? 3 : 1;
              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: columns == 3 ? 2.8 : 4.5,
                children: [
                  _stat('TOTAL INVESTIGATIONS',
                      '${records.length}', Icons.manage_search),
                  _stat('COMPLETED REPORTS',
                      '$completed', Icons.verified_outlined),
                  _stat('PROCESSING',
                      '$processing', Icons.hourglass_top_rounded),
                ],
              );
            },
          ),

          const SizedBox(height: 32),

          Text(
            'INVESTIGATION ARCHIVE',
            style: AppTypography.monoLabel.copyWith(
              color: AppColors.mossGreen,
              letterSpacing: 1.3,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your Research History',
            style: AppTypography.displayMedium.copyWith(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          TextField(
            onChanged: (value) => setState(() => _search = value),
            decoration: InputDecoration(
              hintText: 'Search products or categories...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: AppColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: ['All', 'Completed', 'Processing', 'Failed']
                .map((filter) =>
                ChoiceChip(
                  label: Text(filter),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                  selectedColor: AppColors.mossGreen.withValues(alpha: 0.25),
                  labelStyle: TextStyle(
                    color: _filter == filter
                        ? AppColors.darkGreen
                        : AppColors.textDarkMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ))
                .toList(),
          ),

          const SizedBox(height: 20),

          if (filtered.isEmpty)
            _emptyState()
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: filtered
                    .asMap()
                    .entries
                    .map((entry) {
                  final record = entry.value;
                  final last = entry.key == filtered.length - 1;

                  return Column(
                    children: [
                      _recordTile(context, record),
                      if (!last) const Divider(height: 1),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'INTELLIGENCE ARCHIVE',
                style: AppTypography.monoLabel.copyWith(
                  color: AppColors.mossGreen,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Investigation History',
                style: AppTypography.displayLarge.copyWith(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Access and review your previous product investigations.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textDarkMuted,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Back to overview',
          onPressed: () => context.go('/overview'),
          icon: const Icon(Icons.home_outlined),
        ),
      ],
    );
  }

  Widget _stat(String title, String value, IconData icon) {
    return AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.mossGreen.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.darkGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.monoLabel.copyWith(
                  fontSize: 10,
                  color: AppColors.textDarkMuted,
                )),
                const SizedBox(height: 5),
                Text(value, style: AppTypography.displayMedium.copyWith(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recordTile(BuildContext context, InvestigationRecord record) {
    return InkWell(
      onTap: () {
        restoreInvestigationRecord(ref, record);
        showDialog(
          context: context,
          builder: (_) => InvestigationDetailDialog(record: record),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const Icon(
              Icons.analytics_outlined,
              color: AppColors.midnightGreen,
              size: 25,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.query,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${record.category} • ${record.date}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textDarkMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${record.findingsCount} findings',
                    style: AppTypography.monoLabel.copyWith(
                      color: AppColors.midnightGreen,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            StatusBadge(status: record.status),
            const SizedBox(width: 5),
            const Icon(Icons.chevron_right, color: AppColors.textDarkMuted),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const Icon(Icons.search_off,
                size: 45, color: AppColors.mossGreen),
            const SizedBox(height: 12),
            Text(
              'No investigations found',
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try changing your search or filter.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textDarkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
