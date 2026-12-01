import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/responsive_layout.dart';
import '../../../core/widgets/app_lottie_player.dart';
import '../../../core/widgets/app_search_input.dart';

class HeroSection extends StatelessWidget {
  final ValueChanged<String> onSearchSubmitted;

  const HeroSection({
    super.key,
    required this.onSearchSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withValues(alpha: 0.2),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background Botanical Accent Circles
          Positioned(
            right: -60,
            top: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                color: AppColors.mossGreen.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.rosyBrown.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(36),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 6,
                        child: _HeroContent(
                          onSearchSubmitted: onSearchSubmitted,
                        ),
                      ),
                      const SizedBox(width: 36),
                      const Expanded(
                        flex: 4,
                        child: Center(
                          child: AppLottiePlayer(
                            type: LottieAnimationType.hero,
                            size: 290,
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      const Center(
                        child: AppLottiePlayer(
                          type: LottieAnimationType.hero,
                          size: 200,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _HeroContent(
                        onSearchSubmitted: onSearchSubmitted,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _HeroContent extends StatelessWidget {
  final ValueChanged<String> onSearchSubmitted;

  const _HeroContent({required this.onSearchSubmitted});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Engine Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.mossGreen.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.mossGreen.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 14,
                color: AppColors.beige,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'AI-POWERED PRODUCT & MARKET INTELLIGENCE',
                  style: AppTypography.monoLabel.copyWith(
                    color: AppColors.beige,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),

        const SizedBox(height: 18),

        // Hero Heading
        Text(
          AppConstants.heroTitle,
          style: AppTypography.displayLarge.copyWith(
            color: AppColors.beige,
            fontSize: ResponsiveLayout.isMobile(context) ? 26 : 34,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.2, end: 0),

        const SizedBox(height: 14),

        // Hero Subtext
        Text(
          AppConstants.heroSubtext,
          style: AppTypography.bodyLarge.copyWith(
            color: AppColors.mossGreen,
            fontSize: 16,
            height: 1.5,
          ),
        ).animate().fadeIn(delay: 200.ms, duration: 400.ms).slideY(begin: 0.2, end: 0),

        const SizedBox(height: 28),

        // Prominent Search Bar
        AppSearchInput(
          onSubmitted: onSearchSubmitted,
          onSecondaryAction: () {
            context.go('/demand-discovery');
          },
        ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.2, end: 0),
      ],
    );
  }
}
