import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';

class ProfileMenuDialog extends StatelessWidget {
  const ProfileMenuDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        width: 380,
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorderLight, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGreen.withValues(alpha: 0.15),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.darkGreen,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.mossGreen,
                    child: Text(
                      'MX',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alex Mercer',
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.beige,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Senior Product Strategist',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.mossGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.mossGreen.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppColors.mossGreen, width: 0.8),
                          ),
                          child: Text(
                            'PRO TIER PLAN',
                            style: AppTypography.monoLabel.copyWith(
                              fontSize: 9,
                              color: AppColors.beige,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _ProfileOptionTile(
                    icon: Icons.shield_outlined,
                    title: 'Intelligence Quota',
                    subtitle: '4,850 / 5,000 monthly searches remaining',
                  ),
                  _ProfileOptionTile(
                    icon: Icons.key_outlined,
                    title: 'API Credentials',
                    subtitle: 'FastAPI & Scrapingdog tokens active',
                  ),
                  _ProfileOptionTile(
                    icon: Icons.palette_outlined,
                    title: 'Botanical Theme',
                    subtitle: 'Strict 5-Color System Active',
                  ),
                  const Divider(height: 24),
                  AppButton(
                    text: 'Close Account Settings',
                    variant: AppButtonVariant.secondary,
                    width: double.infinity,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.midnightGreen, size: 20),
      title: Text(
        title,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textDarkPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.textDarkMuted,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    );
  }
}
