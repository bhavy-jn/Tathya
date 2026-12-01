import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// Botanical Motion Fallbacks in case of high-res animation rendering or fallback
class HeroBotanicalAnimation extends StatefulWidget {
  final double size;
  const HeroBotanicalAnimation({super.key, this.size = 320});

  @override
  State<HeroBotanicalAnimation> createState() => _HeroBotanicalAnimationState();
}

class _HeroBotanicalAnimationState extends State<HeroBotanicalAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _HeroBotanicalPainter(_controller.value),
        );
      },
    );
  }
}

class _HeroBotanicalPainter extends CustomPainter {
  final double progress;
  _HeroBotanicalPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.8;

    // Background Glow
    final glowPaint = Paint()
      ..color = AppColors.mossGreen.withValues(alpha: 0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
    canvas.drawCircle(center, radius * 1.3, glowPaint);

    // Outer Orbit Ring 1
    final ring1Paint = Paint()
      ..color = AppColors.mossGreen.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(progress * 2 * math.pi);
    canvas.drawCircle(Offset.zero, radius, ring1Paint);

    // Orbiting Nodes
    final nodePaint = Paint()..color = AppColors.beige;
    final nodeGlow = Paint()..color = AppColors.rosyBrown;

    for (int i = 0; i < 4; i++) {
      final angle = (i * math.pi / 2) + (progress * 2 * math.pi);
      final dx = radius * math.cos(angle);
      final dy = radius * math.sin(angle);
      canvas.drawCircle(Offset(dx, dy), 8, nodeGlow);
      canvas.drawCircle(Offset(dx, dy), 5, nodePaint);
    }
    canvas.restore();

    // Inner Orbit Ring 2 (Counter-rotation)
    final ring2Paint = Paint()
      ..color = AppColors.rosyBrown.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-progress * 2 * math.pi * 1.5);
    canvas.drawCircle(Offset.zero, radius * 0.65, ring2Paint);

    for (int i = 0; i < 3; i++) {
      final angle = (i * 2 * math.pi / 3) - (progress * 2 * math.pi * 1.5);
      final dx = (radius * 0.65) * math.cos(angle);
      final dy = (radius * 0.65) * math.sin(angle);
      canvas.drawCircle(Offset(dx, dy), 4, Paint()..color = AppColors.midnightGreen);
    }
    canvas.restore();

    // Center Core Badge
    final coreBg = Paint()..color = AppColors.mossGreen;
    canvas.drawCircle(center, 28, coreBg);

    final coreText = Paint()..color = AppColors.darkGreen;
    canvas.drawCircle(center, 14, coreText);
  }

  @override
  bool shouldRepaint(covariant _HeroBotanicalPainter oldDelegate) => true;
}

/// ClaimGap Animation Fallback
class ClaimGapAnimation extends StatefulWidget {
  final double size;
  const ClaimGapAnimation({super.key, this.size = 120});

  @override
  State<ClaimGapAnimation> createState() => _ClaimGapAnimationState();
}

class _ClaimGapAnimationState extends State<ClaimGapAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _ClaimGapPainter(_controller.value),
        );
      },
    );
  }
}

class _ClaimGapPainter extends CustomPainter {
  final double value;
  _ClaimGapPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final claimLine = Paint()
      ..color = AppColors.rosyBrown
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final realityLine = Paint()
      ..color = AppColors.darkGreen
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path1 = Path();
    final path2 = Path();

    path1.moveTo(10, size.height * 0.4);
    path1.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.2 + (value * 15),
      size.width - 10,
      size.height * 0.4,
    );

    path2.moveTo(10, size.height * 0.6);
    path2.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.8 - (value * 15),
      size.width - 10,
      size.height * 0.6,
    );

    canvas.drawPath(path1, claimLine);
    canvas.drawPath(path2, realityLine);

    // Gap indicator line
    final gapPaint = Paint()
      ..color = AppColors.mossGreen
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final midX = size.width * 0.5;
    canvas.drawLine(
      Offset(midX, size.height * 0.2 + (value * 15)),
      Offset(midX, size.height * 0.8 - (value * 15)),
      gapPaint,
    );

    canvas.drawCircle(Offset(midX, center.dy), 6, Paint()..color = AppColors.mossGreen);
  }

  @override
  bool shouldRepaint(covariant _ClaimGapPainter oldDelegate) => true;
}

/// GhostMarket Nodes Animation Fallback
class GhostMarketAnimation extends StatefulWidget {
  final double size;
  const GhostMarketAnimation({super.key, this.size = 120});

  @override
  State<GhostMarketAnimation> createState() => _GhostMarketAnimationState();
}

class _GhostMarketAnimationState extends State<GhostMarketAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _GhostMarketPainter(_controller.value),
        );
      },
    );
  }
}

class _GhostMarketPainter extends CustomPainter {
  final double progress;
  _GhostMarketPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    final linePaint = Paint()
      ..color = AppColors.midnightGreen.withValues(alpha: 0.4)
      ..strokeWidth = 1.5;

    final nodes = <Offset>[];
    for (int i = 0; i < 5; i++) {
      final angle = (i * 2 * math.pi / 5) + (progress * 2 * math.pi);
      nodes.add(Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      ));
    }

    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        canvas.drawLine(nodes[i], nodes[j], linePaint);
      }
    }

    for (final node in nodes) {
      canvas.drawCircle(node, 6, Paint()..color = AppColors.midnightGreen);
      canvas.drawCircle(node, 3, Paint()..color = AppColors.beige);
    }
  }

  @override
  bool shouldRepaint(covariant _GhostMarketPainter oldDelegate) => true;
}

/// DemandGhost Radar Animation Fallback
class DemandGhostAnimation extends StatefulWidget {
  final double size;
  const DemandGhostAnimation({super.key, this.size = 120});

  @override
  State<DemandGhostAnimation> createState() => _DemandGhostAnimationState();
}

class _DemandGhostAnimationState extends State<DemandGhostAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _DemandGhostPainter(_controller.value),
        );
      },
    );
  }
}

class _DemandGhostPainter extends CustomPainter {
  final double progress;
  _DemandGhostPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width * 0.45;

    final ringPaint = Paint()
      ..color = AppColors.mossGreen.withValues(alpha: 1.0 - progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, maxRadius * progress, ringPaint);
    canvas.drawCircle(
      center,
      maxRadius * 0.5,
      Paint()
        ..color = AppColors.mossGreen.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(center, 6, Paint()..color = AppColors.mossGreen);
  }

  @override
  bool shouldRepaint(covariant _DemandGhostPainter oldDelegate) => true;
}
