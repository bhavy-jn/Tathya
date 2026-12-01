import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool enableHover;
  final double borderRadius;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.enableHover = true,
    this.borderRadius = 16,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final effectiveBorderColor = widget.borderColor ??
        (_isHovered && widget.enableHover
            ? AppColors.mossGreen
            : AppColors.cardBorderLight);

    final effectiveBg = widget.backgroundColor ?? AppColors.surfaceLight;

    return MouseRegion(
      onEnter: (_) {
        if (widget.enableHover) setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (widget.enableHover) setState(() => _isHovered = false);
      },
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(
            0.0,
            _isHovered && widget.enableHover && widget.onTap != null ? -3.0 : 0.0,
            0.0,
          ),
          padding: widget.padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: effectiveBg,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: effectiveBorderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: _isHovered && widget.enableHover
                    ? AppColors.darkGreen.withValues(alpha: 0.08)
                    : AppColors.shadowColor,
                blurRadius: _isHovered && widget.enableHover ? 16 : 6,
                offset: Offset(0, _isHovered && widget.enableHover ? 8 : 2),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
