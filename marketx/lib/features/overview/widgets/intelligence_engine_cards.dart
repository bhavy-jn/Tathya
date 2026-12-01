import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_lottie_player.dart';

class IntelligenceEngineCards extends StatelessWidget {
  const IntelligenceEngineCards({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    final cards = [
      _EngineCardData(
        name: AppConstants.claimGapName,
        tagline: AppConstants.claimGapTagline,
        description: AppConstants.claimGapDescription,
        accentColor: AppColors.rosyBrown,
        lottieType: LottieAnimationType.claimGap,
        icon: Icons.assignment_late_outlined,
        route: '/claim-gap',
        badgeText: 'ENGINE 01',
      ),
      _EngineCardData(
        name: AppConstants.ghostMarketName,
        tagline: AppConstants.ghostMarketTagline,
        description: AppConstants.ghostMarketDescription,
        accentColor: AppColors.midnightGreen,
        lottieType: LottieAnimationType.ghostMarket,
        icon: Icons.hub_outlined,
        route: '/ghost-market',
        badgeText: 'ENGINE 02',
      ),
      _EngineCardData(
        name: AppConstants.demandGhostName,
        tagline: AppConstants.demandGhostTagline,
        description: AppConstants.demandGhostDescription,
        accentColor: AppColors.mossGreen,
        lottieType: LottieAnimationType.demandGhost,
        icon: Icons.radar_outlined,
        route: '/demand-ghost',
        badgeText: 'ENGINE 03',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'THREE INTELLIGENCE ENGINES',
                    style: AppTypography.monoLabel.copyWith(
                      color: AppColors.mossGreen,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Core Discovery Infrastructure',
                    style: AppTypography.titleLarge.copyWith(
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        if (isDesktop)
          Row(
            children: cards
                .asMap()
                .entries
                .map((entry) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: entry.key < cards.length - 1 ? 20.0 : 0.0,
                        ),
                        child: _EngineCardWidget(
                          data: entry.value,
                          delayIndex: entry.key,
                        ),
                      ),
                    ))
                .toList(),
          )
        else
          Column(
            children: cards
                .asMap()
                .entries
                .map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: _EngineCardWidget(
                        data: entry.value,
                        delayIndex: entry.key,
                      ),
                    ))
                .toList(),
          ),
      ],
    );
  }
}

class _EngineCardData {
  final String name;
  final String tagline;
  final String description;
  final Color accentColor;
  final LottieAnimationType lottieType;
  final IconData icon;
  final String route;
  final String badgeText;

  _EngineCardData({
    required this.name,
    required this.tagline,
    required this.description,
    required this.accentColor,
    required this.lottieType,
    required this.icon,
    required this.route,
    required this.badgeText,
  });
}

class _EngineCardWidget extends StatelessWidget {
  final _EngineCardData data;
  final int delayIndex;

  const _EngineCardWidget({
    required this.data,
    required this.delayIndex,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.go(data.route),
      padding: const EdgeInsets.all(24),
      borderColor: data.accentColor.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: data.accentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: data.accentColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  data.badgeText,
                  style: AppTypography.monoLabel.copyWith(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
              AppLottiePlayer(
                type: data.lottieType,
                size: 54,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data.name,
            style: AppTypography.titleLarge.copyWith(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            data.tagline,
            style: AppTypography.titleSmall.copyWith(
              color: data.accentColor == AppColors.rosyBrown
                  ? const Color(0xFF8C463D)
                  : data.accentColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            data.description,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textDarkSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Explore Engine',
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: AppColors.darkGreen,
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: (delayIndex * 150).ms, duration: 450.ms).slideY(begin: 0.1, end: 0);
  }
}
