import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/empty_state_view.dart';

class ProductInvestigationPlaceholderScreen extends StatelessWidget {
  final String? initialQuery;

  const ProductInvestigationPlaceholderScreen({
    super.key,
    this.initialQuery,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      title: 'Product Investigation Engine',
      tagline: 'Deep Product Claim & Reality Multi-Source Analysis',
      description:
          'This feature is being enhanced for Phase 2 & Phase 3. It will connect live Scrapingdog multi-channel web scraping to Python FastAPI backend algorithms.',
      icon: Icons.search_outlined,
      engineBadgeText: 'Investigation Module',
      upcomingFeatures: const [
        'Real-time Scrapingdog e-commerce review extraction',
        'NLP sentiment & claim verification matrix',
        'Direct URL e-commerce product comparison',
        'PDF/JSON executive intelligence report exporter',
      ],
      onPrimaryAction: () => context.go('/overview'),
    );
  }
}
