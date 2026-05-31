import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';

enum TixoButtonStyle { primary, secondary, tertiary, danger }

class TixoButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final TixoButtonStyle style;
  final double? width;
  final double height;
  final IconData? icon;
  final double fontSize;

  const TixoButton({
    super.key,
    required this.label,
    this.onTap,
    this.style = TixoButtonStyle.primary,
    this.width,
    this.height = 52,
    this.icon,
    this.fontSize = 14,
  });

  @override
  State<TixoButton> createState() => _TixoButtonState();
}

class _TixoButtonState extends State<TixoButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _bg {
    switch (widget.style) {
      case TixoButtonStyle.primary:   return AppColors.buttonPrimary;
      case TixoButtonStyle.secondary: return AppColors.buttonSecondary;
      case TixoButtonStyle.tertiary:  return AppColors.buttonTertiary;
      case TixoButtonStyle.danger:    return AppColors.danger;
    }
  }

  Color get _fg {
    switch (widget.style) {
      case TixoButtonStyle.primary:   return Colors.white;
      case TixoButtonStyle.secondary: return AppColors.accent;    // gold on dark card
      case TixoButtonStyle.tertiary:  return AppColors.primary;   // orange on dark
      case TixoButtonStyle.danger:    return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        _controller.forward();
      },
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: widget.width ?? double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.onTap == null ? AppColors.cellEmpty : _bg,
            borderRadius: BorderRadius.circular(widget.height / 2),
            boxShadow: widget.onTap == null
                ? []
                : [
                    BoxShadow(
                      color: _bg.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: _fg, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  color: widget.onTap == null ? AppColors.textLight : _fg,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
