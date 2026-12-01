import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import 'profile_menu_dialog.dart';

class Sidebar extends ConsumerWidget {
  final String currentPath;

  const Sidebar({
    super.key,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCollapsed = ref.watch(sidebarCollapsedProvider);
    final width = isCollapsed ? 80.0 : 270.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.fastOutSlowIn,
      width: width,
      decoration: const BoxDecoration(
        color: AppColors.sidebarBackground,
        border: Border(
          right: BorderSide(color: AppColors.cardBorderDark, width: 1),
        ),
      ),
      child: Column(
        children: [
          // Logo & Branding Header
          _SidebarHeader(isCollapsed: isCollapsed),
          const Divider(color: AppColors.cardBorderDark, height: 1),
          const SizedBox(height: 12),

          // Main Navigation Items
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SidebarNavItem(
                    icon: Icons.dashboard_outlined,
                    selectedIcon: Icons.dashboard,
                    label: 'Overview',
                    route: '/overview',
                    currentPath: currentPath,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarNavItem(
                    icon: Icons.search_outlined,
                    selectedIcon: Icons.search,
                    label: 'Product Investigation',
                    route: '/investigation',
                    currentPath: currentPath,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarNavItem(
                    icon: Icons.explore_outlined,
                    selectedIcon: Icons.explore,
                    label: 'Demand Discovery',
                    route: '/demand-discovery',
                    currentPath: currentPath,
                    isCollapsed: isCollapsed,
                  ),
                  _SidebarNavItem(
                    icon: Icons.history_outlined,
                    selectedIcon: Icons.history,
                    label: 'Investigation History',
                    route: '/history',
                    currentPath: currentPath,
                    isCollapsed: isCollapsed,
                  ),

                  const SizedBox(height: 20),
                  if (!isCollapsed) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Text(
                        'INTELLIGENCE ENGINES',
                        style: AppTypography.monoLabel.copyWith(
                          color: AppColors.mossGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ] else ...[
                    const Divider(color: AppColors.cardBorderDark, height: 16),
                  ],

                  _SidebarNavItem(
                    icon: Icons.assignment_late_outlined,
                    selectedIcon: Icons.assignment_late,
                    label: 'ClaimGap',
                    badge: 'Claim Discrepancy',
                    route: '/claim-gap',
                    currentPath: currentPath,
                    isCollapsed: isCollapsed,
                    accentColor: AppColors.claimGapAccent,
                  ),
                  _SidebarNavItem(
                    icon: Icons.hub_outlined,
                    selectedIcon: Icons.hub,
                    label: 'GhostMarket',
                    badge: 'Product Mapping',
                    route: '/ghost-market',
                    currentPath: currentPath,
                    isCollapsed: isCollapsed,
                    accentColor: AppColors.ghostMarketAccent,
                  ),
                  _SidebarNavItem(
                    icon: Icons.radar_outlined,
                    selectedIcon: Icons.radar,
                    label: 'DemandGhost',
                    badge: 'Market Gap',
                    route: '/demand-ghost',
                    currentPath: currentPath,
                    isCollapsed: isCollapsed,
                    accentColor: AppColors.demandGhostAccent,
                  ),
                  _SidebarNavItem(
                    icon: Icons.verified_user_outlined,
                    selectedIcon: Icons.verified_user,
                    label: 'Our Recommendation',
                    badge: 'Recommendation',
                    route: '/recommendation',
                    currentPath: currentPath,
                    isCollapsed: isCollapsed,
                    accentColor: AppColors.mossGreen,
                  ),
                ],
              ),
            ),
          ),

          const Divider(color: AppColors.cardBorderDark, height: 1),

          // Bottom Section: Settings & Collapse Toggle & Profile
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                _SidebarNavItem(
                  icon: Icons.settings_outlined,
                  selectedIcon: Icons.settings,
                  label: 'Settings',
                  route: '/settings',
                  currentPath: currentPath,
                  isCollapsed: isCollapsed,
                ),
                const SizedBox(height: 6),

                // Collapse Toggle
                InkWell(
                  onTap: () {
                    ref.read(sidebarCollapsedProvider.notifier).state = !isCollapsed;
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.cardBorderDark.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment:
                          isCollapsed ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween,
                      children: [
                        if (!isCollapsed)
                          Expanded(
                            child: Text(
                              'Collapse Navigation',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textLightMuted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        Icon(
                          isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                          color: AppColors.beige,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // User Profile Footer Button
                InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ProfileMenuDialog(),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.cardBorderDark.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.mossGreen,
                          child: Text(
                            'MX',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.darkGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!isCollapsed) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Alex Mercer',
                                  style: AppTypography.labelMedium.copyWith(
                                    color: AppColors.beige,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  'Senior Analyst',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textLightMuted,
                                    fontSize: 11,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.more_vert,
                            color: AppColors.textLightMuted,
                            size: 18,
                          ),
                        ],
                      ],
                    ),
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

class _SidebarHeader extends StatelessWidget {
  final bool isCollapsed;
  const _SidebarHeader({required this.isCollapsed});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.mossGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.auto_graph_rounded,
              color: AppColors.darkGreen,
              size: 22,
            ),
          ),
          if (!isCollapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          AppConstants.appName,
                          style: AppTypography.titleLarge.copyWith(
                            color: AppColors.beige,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.mossGreen.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.mossGreen, width: 0.8),
                        ),
                        child: Text(
                          'v1.0',
                          style: AppTypography.monoLabel.copyWith(
                            fontSize: 9,
                            color: AppColors.mossGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Intelligence Engine',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textLightMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatefulWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? badge;
  final String route;
  final String currentPath;
  final bool isCollapsed;
  final Color? accentColor;

  const _SidebarNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badge,
    required this.route,
    required this.currentPath,
    required this.isCollapsed,
    this.accentColor,
  });

  @override
  State<_SidebarNavItem> createState() => _SidebarNavItemState();
}

class _SidebarNavItemState extends State<_SidebarNavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.currentPath.startsWith(widget.route);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Tooltip(
        message: widget.isCollapsed ? widget.label : '',
        child: InkWell(
          onTap: () {
            context.go(widget.route);
          },
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.symmetric(vertical: 3),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.mossGreen.withValues(alpha: 0.2)
                  : (_isHovered
                      ? AppColors.cardBorderDark.withValues(alpha: 0.5)
                      : Colors.transparent),
              borderRadius: BorderRadius.circular(10),
              border: isSelected
                  ? Border.all(color: AppColors.mossGreen.withValues(alpha: 0.6), width: 1)
                  : null,
            ),
            child: Row(
              children: [
                // Active indicator bar
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (widget.accentColor ?? AppColors.mossGreen)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isSelected ? widget.selectedIcon : widget.icon,
                  size: 20,
                  color: isSelected
                      ? (widget.accentColor ?? AppColors.mossGreen)
                      : (_isHovered ? AppColors.beige : AppColors.textLightMuted),
                ),
                if (!widget.isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: AppTypography.labelMedium.copyWith(
                        color: isSelected
                            ? AppColors.beige
                            : (_isHovered ? AppColors.beige : AppColors.textLightPrimary),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (widget.badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: (widget.accentColor ?? AppColors.mossGreen).withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.badge!,
                        style: AppTypography.monoLabel.copyWith(
                          fontSize: 9,
                          color: AppColors.beige,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
