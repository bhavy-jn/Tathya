import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/empty_state_view.dart';

class ClaimGapPlaceholderScreen extends StatelessWidget {
  const ClaimGapPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      title: 'ClaimGap Engine',
      tagline: 'Brand Claims vs Customer Reality Verification',
      description:
          'ClaimGap isolates advertised marketing promises (battery, thermals, durability, ingredients) against real-world user evidence.',
      icon: Icons.assignment_late_outlined,
      engineBadgeText: 'Engine 01 • ClaimGap',
      upcomingFeatures: const [
        'Automated claim extraction from product landing pages',
        'Customer experience sentiment discrepancy index',
        'Verification score (0-10) with source evidence links',
        'Manufacturer warning & discrepancy notification alerts',
      ],
      onPrimaryAction: () => context.go('/overview'),
    );
  }
}
