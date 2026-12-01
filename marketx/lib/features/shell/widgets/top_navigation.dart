import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import 'notification_popover.dart';
import 'profile_menu_dialog.dart';

class TopNavigation extends ConsumerWidget {
  final String currentPath;
  final VoidCallback? onMobileMenuPressed;

  const TopNavigation({
    super.key,
    required this.currentPath,
    this.onMobileMenuPressed,
  });

  String get _pageTitle {
    switch (currentPath) {
      case '/overview':
        return 'Overview Dashboard';
      case '/investigation':
        return 'Product Investigation';
      case '/demand-discovery':
        return 'Demand Discovery';
      case '/history':
        return 'Investigation History';
      case '/claim-gap':
        return 'ClaimGap Intelligence';
      case '/ghost-market':
        return 'GhostMarket Engine';
      case '/demand-ghost':
        return 'DemandGhost Radar';
      case '/recommendation':
        return 'Our Recommendation Layer';
      case '/settings':
        return 'Application Settings';
      default:
        return 'Tathya Intelligence';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      constraints: const BoxConstraints(minHeight: 70),
      padding: EdgeInsets.symmetric(
        horizontal: screenWidth < 600 ? 12 : 24,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceLight,
        border: Border(
          bottom: BorderSide(color: AppColors.cardBorderLight, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (onMobileMenuPressed != null) ...[
            IconButton(
              icon: const Icon(Icons.menu, color: AppColors.darkGreen),
              onPressed: onMobileMenuPressed,
            ),
            const SizedBox(width: 4),
          ],

          // Breadcrumb & Page Title
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Tathya',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textDarkMuted,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      '/',
                      style: TextStyle(color: AppColors.cardBorderLight, fontSize: 11),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _pageTitle,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.mossGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _pageTitle,
                  style: AppTypography.titleMedium.copyWith(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: screenWidth < 600 ? 15 : 18,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Search Shortcut Trigger Button
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.darkGreen,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  duration: const Duration(seconds: 2),
                  content: Text(
                    'Quick Search Triggered (Ctrl+K). Use the main search bar on Overview.',
                    style: AppTypography.bodySmall.copyWith(color: AppColors.beige),
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth < 500 ? 10 : 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.backgroundBeige,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.search, size: 16, color: AppColors.midnightGreen),
                  if (screenWidth > 860) ...[
                    const SizedBox(width: 8),
                    Text(
                      'Search product or brand...',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textDarkMuted),
                    ),
                    const SizedBox(width: 14),
                  ] else if (screenWidth > 500) ...[
                    const SizedBox(width: 6),
                  ],
                  if (screenWidth > 500)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.cardBorderLight),
                      ),
                      child: Text(
                        '⌘K',
                        style: AppTypography.monoLabel.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Notifications Button
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_outlined, color: AppColors.darkGreen),
                tooltip: 'Notifications',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const NotificationPopover(),
                  );
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.rosyBrown,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$unreadCount',
                      style: AppTypography.monoLabel.copyWith(
                        fontSize: 9,
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          if (screenWidth > 450) ...[
            const SizedBox(width: 8),
            const SizedBox(height: 28, child: VerticalDivider(width: 1)),
            const SizedBox(width: 12),
          ] else
            const SizedBox(width: 4),

          // User Avatar & Menu
          InkWell(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const ProfileMenuDialog(),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.mossGreen,
                  child: Text(
                    'MX',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (screenWidth > 960) ...[
                  const SizedBox(width: 10),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alex Mercer',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Market Intelligence',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10,
                          color: AppColors.textDarkMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.darkGreen),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
