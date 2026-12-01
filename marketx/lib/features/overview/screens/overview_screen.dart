import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

import '../widgets/hero_section.dart';
import '../widgets/intelligence_engine_cards.dart';
import '../widgets/how_it_works_section.dart';
import '../widgets/statistics_section.dart';
import '../widgets/recent_investigations_section.dart';
import '../widgets/investigation_detail_dialog.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  void _handleSearch(BuildContext context, WidgetRef ref, String query) async {
    if (query.trim().isEmpty) return;

    ref.read(isSearchingProvider.notifier).state = true;

    final targetProduct = startUnifiedInvestigation(ref, query);
    final repo = ref.read(investigationRepositoryProvider);
    final result = await repo.searchAndInvestigate(targetProduct.name);

    ref.read(isSearchingProvider.notifier).state = false;

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => InvestigationDetailDialog(record: result),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSearching = ref.watch(isSearchingProvider);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeroSection(
                onSearchSubmitted: (query) => _handleSearch(context, ref, query),
              ),
              const SizedBox(height: 36),
              const IntelligenceEngineCards(),
              const SizedBox(height: 36),
              const HowItWorksSection(),
              const SizedBox(height: 36),
              const StatisticsSection(),
              const SizedBox(height: 36),
              const RecentInvestigationsSection(),
              const SizedBox(height: 48),
            ],
          ),
        ),
        if (isSearching)
          Container(
            color: Colors.black.withValues(alpha: 0.4),
            child: const Center(
              child: Card(
                elevation: 8,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text(
                        'Tathya Intelligence Engines Analyzing...',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Gathering signals from ClaimGap, GhostMarket & DemandGhost',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
