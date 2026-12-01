import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

import 'app_button.dart';
import 'app_card.dart';

class EmptyStateView extends StatelessWidget {
  final String title;
  final String tagline;
  final String description;
  final IconData icon;
  final String engineBadgeText;
  final List<String> upcomingFeatures;
  final VoidCallback? onPrimaryAction;

  const EmptyStateView({
    super.key,
    required this.title,
    required this.tagline,
    required this.description,
    required this.icon,
    required this.engineBadgeText,
    required this.upcomingFeatures,
    this.onPrimaryAction,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.mossGreen.withValues(alpha: 0.3),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: AppColors.beige,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.mossGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.mossGreen),
                ),
                child: Text(
                  engineBadgeText.toUpperCase(),
                  style: AppTypography.monoLabel.copyWith(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.displayMedium.copyWith(
                  color: AppColors.darkGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tagline,
                textAlign: TextAlign.center,
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.midnightGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                description,
                textAlign: TextAlign.center,
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textDarkSecondary,
                ),
              ),
              const SizedBox(height: 36),
              AppCard(
                padding: const EdgeInsets.all(28),
                backgroundColor: AppColors.surfaceLight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: AppColors.mossGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'PHASE 2 & PHASE 3 ROADMAP PREVIEW',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    ...upcomingFeatures.map((feat) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const ContainerDot(),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                feat,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textDarkPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  AppButton(
                    text: 'Return to Overview Dashboard',
                    icon: Icons.dashboard,
                    variant: AppButtonVariant.primary,
                    onPressed: onPrimaryAction,
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class ContainerDot extends StatelessWidget {
  const ContainerDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: AppColors.mossGreen,
        shape: BoxShape.circle,
      ),
    );
  }
}
