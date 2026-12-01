import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'verified':
        bg = AppColors.mossGreen.withValues(alpha: 0.18);
        fg = AppColors.darkGreen;
        icon = Icons.verified;
        break;
      case 'completed':
        bg = AppColors.midnightGreen.withValues(alpha: 0.15);
        fg = AppColors.midnightGreen;
        icon = Icons.check_circle_outline;
        break;
      case 'engine analyzing':
      case 'analyzing':
        bg = AppColors.rosyBrown.withValues(alpha: 0.2);
        fg = const Color(0xFF8C463D);
        icon = Icons.auto_awesome;
        break;
      default:
        bg = AppColors.mossGreen.withValues(alpha: 0.15);
        fg = AppColors.darkGreen;
        icon = Icons.info_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withValues(alpha: 0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            status,
            style: AppTypography.labelSmall.copyWith(
              color: fg,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
