import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';

class NotificationPopover extends StatelessWidget {
  const NotificationPopover({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      alignment: Alignment.topRight,
      insetPadding: const EdgeInsets.only(top: 70, right: 24),
      child: Container(
        width: 360,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorderLight, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGreen.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.notifications_active,
                        color: AppColors.mossGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Intelligence Alerts',
                        style: AppTypography.titleMedium.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.rosyBrown.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '3 NEW',
                      style: AppTypography.monoLabel.copyWith(
                        fontSize: 10,
                        color: const Color(0xFF8C463D),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _NotificationItem(
              title: 'ClaimGap Alert',
              message: '14 new battery claim discrepancies logged for Wireless Earbuds under ₹3,000.',
              time: '12m ago',
              icon: Icons.assignment_late_outlined,
              color: AppColors.rosyBrown,
            ),
            _NotificationItem(
              title: 'GhostMarket Relationship Mapped',
              message: 'White-label supplier correlation found between 5 audio D2C brands.',
              time: '1h ago',
              icon: Icons.hub_outlined,
              color: AppColors.midnightGreen,
            ),
            _NotificationItem(
              title: 'DemandGhost Signal Spike',
              message: 'Customer complaint volume for lightweight power bricks rose +42%.',
              time: '3h ago',
              icon: Icons.radar_outlined,
              color: AppColors.mossGreen,
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: AppButton(
                text: 'Dismiss Alerts',
                variant: AppButtonVariant.ghost,
                width: double.infinity,
                height: 36,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final Color color;

  const _NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.cardBorderLight, width: 0.8),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: AppTypography.labelMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDarkPrimary,
                      ),
                    ),
                    Text(
                      time,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10,
                        color: AppColors.textDarkMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textDarkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
