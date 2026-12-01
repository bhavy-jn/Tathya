import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/empty_state_view.dart';

class DemandGhostPlaceholderScreen extends StatelessWidget {
  const DemandGhostPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      title: 'DemandGhost Radar',
      tagline: 'Unmet Customer Needs & Market Gap Identification',
      description:
          'DemandGhost aggregates recurring user frustrations, missing feature requests, and unserved product categories to spot commercial opportunities.',
      icon: Icons.radar_outlined,
      engineBadgeText: 'Engine 03 • DemandGhost',
      upcomingFeatures: const [
        'Frustration topic clustering across 1,000+ review threads',
        'Market demand gap volume index & trend velocity',
        'Direct innovation brief generator for product managers',
        'Opportunity score matrix across price brackets',
      ],
      onPrimaryAction: () => context.go('/overview'),
    );
  }
}
