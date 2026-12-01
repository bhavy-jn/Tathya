import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/empty_state_view.dart';

class GhostMarketPlaceholderScreen extends StatelessWidget {
  const GhostMarketPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      title: 'GhostMarket Engine',
      tagline: 'Hidden Product Relationships & White-Label Detection',
      description:
          'GhostMarket maps component similarities, shared chassis designs, and OEM contract manufacturer relationships across competing brands.',
      icon: Icons.hub_outlined,
      engineBadgeText: 'Engine 02 • GhostMarket',
      upcomingFeatures: const [
        'Interactive node graph of OEM & white-label networks',
        'Component specification matching algorithm',
        'Rebranded product twin discovery across global marketplaces',
        'Cost-performance arbitrage finder',
      ],
      onPrimaryAction: () => context.go('/overview'),
    );
  }
}
