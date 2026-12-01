import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/empty_state_view.dart';

class DemandDiscoveryPlaceholderScreen extends StatelessWidget {
  const DemandDiscoveryPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      title: 'Demand Discovery Portal',
      tagline: 'Macro Market Demand & White-Space Discovery',
      description:
          'Uncover high-velocity unmet demand signals across entire product categories before competitors enter.',
      icon: Icons.explore_outlined,
      engineBadgeText: 'Market Discovery',
      upcomingFeatures: const [
        'Category-wide gap heatmap visualization',
        'Emerging customer requirement prediction',
        'Cross-platform query volume synthesis',
        'Direct innovation opportunity ranking',
      ],
      onPrimaryAction: () => context.go('/overview'),
    );
  }
}
