import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'animated_fallbacks.dart';

enum LottieAnimationType {
  hero,
  claimGap,
  ghostMarket,
  demandGhost,
  processFlow,
}

class AppLottiePlayer extends StatelessWidget {
  final LottieAnimationType type;
  final double size;

  const AppLottiePlayer({
    super.key,
    required this.type,
    this.size = 200,
  });

  String get _assetPath {
    switch (type) {
      case LottieAnimationType.hero:
        return 'assets/animations/hero_intelligence.json';
      case LottieAnimationType.claimGap:
        return 'assets/animations/claim_gap_analysis.json';
      case LottieAnimationType.ghostMarket:
        return 'assets/animations/ghost_market_nodes.json';
      case LottieAnimationType.demandGhost:
        return 'assets/animations/demand_ghost_radar.json';
      case LottieAnimationType.processFlow:
        return 'assets/animations/process_flow.json';
    }
  }

  Widget _buildFallback() {
    switch (type) {
      case LottieAnimationType.hero:
        return HeroBotanicalAnimation(size: size);
      case LottieAnimationType.claimGap:
        return ClaimGapAnimation(size: size);
      case LottieAnimationType.ghostMarket:
        return GhostMarketAnimation(size: size);
      case LottieAnimationType.demandGhost:
        return DemandGhostAnimation(size: size);
      case LottieAnimationType.processFlow:
        return HeroBotanicalAnimation(size: size * 0.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        _assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallback();
        },
      ),
    );
  }
}
