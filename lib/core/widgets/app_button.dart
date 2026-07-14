// lib/core/widgets/app_button.dart
//
// AppButton — a single, composable button widget that covers every variant
// needed across TraceIt:  primary (solid), secondary (outlined), ghost
// (text-only), success, and danger.
//
// Features:
//   • Animated 0.96× scale press feedback via ScaleTransition
//   • HapticFeedback on tap
//   • Loading spinner (replaces label while isLoading is true)
//   • Leading and trailing icon support
//   • Disabled state (onPressed == null)  — colour fades to 40 % opacity
//   • fullWidth (default) or hug-content sizing

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';

// ─── Variant enum ─────────────────────────────────────────────────────────────

enum AppButtonVariant { primary, secondary, success, danger, ghost }

// ─── AppButton ────────────────────────────────────────────────────────────────

class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant      = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading    = false,
    this.fullWidth    = true,
    this.height       = AppSizes.buttonHeight,
    this.textSize     = 15,
    this.color,
    this.radius,
  });

  final String           label;
  final VoidCallback?    onPressed;
  final AppButtonVariant variant;
  final IconData?        icon;
  final IconData?        trailingIcon;
  final bool             isLoading;
  final bool             fullWidth;
  final double           height;
  final double           textSize;

  /// Override the default colour for this variant.
  final Color?  color;

  /// Override border-radius (defaults to [AppSizes.radiusMd]).
  final double? radius;

  @override
  State<AppButton> createState() => _AppButtonState();
}

// ─────────────────────────────────────────────────────────────────────────────

class _AppButtonState extends State<AppButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync:      this,
      duration:   AppSizes.durationFast,
      lowerBound: 0.0,
      upperBound: 0.05,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Tap handlers ──────────────────────────────────────────────────────

  void _onTapDown(TapDownDetails _) {
    if (widget.onPressed != null && !widget.isLoading) _animCtrl.forward();
  }

  void _onTapUp(TapUpDetails _)  => _animCtrl.reverse();
  void _onTapCancel()            => _animCtrl.reverse();

  void _handleTap() {
    if (widget.onPressed != null && !widget.isLoading) {
      HapticFeedback.lightImpact();
      widget.onPressed!();
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = widget.radius ?? AppSizes.radiusMd;

    return GestureDetector(
      onTapDown:   _onTapDown,
      onTapUp:     _onTapUp,
      onTapCancel: _onTapCancel,
      onTap:       _handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: SizedBox(
          width:  widget.fullWidth ? double.infinity : null,
          height: widget.height,
          child:  _buildVariant(isDark, radius),
        ),
      ),
    );
  }

  // ── Variant builder ───────────────────────────────────────────────────

  Widget _buildVariant(bool isDark, double radius) {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return _solidButton(
          bg:     widget.color ?? AppColors.primary,
          fg:     Colors.white,
          radius: radius,
        );

      case AppButtonVariant.success:
        return _solidButton(
          bg:     widget.color ?? AppColors.success,
          fg:     Colors.white,
          radius: radius,
        );

      case AppButtonVariant.danger:
        return _solidButton(
          bg:     widget.color ?? AppColors.error,
          fg:     Colors.white,
          radius: radius,
        );

      case AppButtonVariant.secondary:
        final color = widget.color ??
            (isDark ? AppColors.primaryLight : AppColors.primary);
        return _outlinedButton(color: color, radius: radius);

      case AppButtonVariant.ghost:
        final color = widget.color ??
            (isDark ? AppColors.textSecondaryDark : AppColors.textSecondary);
        return _ghostButton(color: color, radius: radius);
    }
  }

  // ── Solid (primary / success / danger) ───────────────────────────────

  Widget _solidButton({
    required Color  bg,
    required Color  fg,
    required double radius,
  }) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    return Material(
      color:        Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: Ink(
        decoration: BoxDecoration(
          color:        isDisabled ? bg.withOpacity(0.40) : bg,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color:      bg.withOpacity(0.25),
                    blurRadius: 8,
                    offset:     const Offset(0, 3),
                  ),
                ],
        ),
        child: Center(child: _child(fg)),
      ),
    );
  }

  // ── Outlined (secondary) ─────────────────────────────────────────────

  Widget _outlinedButton({required Color color, required double radius}) {
    final isDisabled     = widget.onPressed == null || widget.isLoading;
    final effectiveColor = isDisabled ? color.withOpacity(0.40) : color;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: effectiveColor, width: 1.5),
      ),
      child: Center(child: _child(effectiveColor)),
    );
  }

  // ── Ghost (text-only) ─────────────────────────────────────────────────

  Widget _ghostButton({required Color color, required double radius}) {
    final isDisabled     = widget.onPressed == null || widget.isLoading;
    final effectiveColor = isDisabled ? color.withOpacity(0.40) : color;

    return Center(child: _child(effectiveColor));
  }

  // ── Shared child ──────────────────────────────────────────────────────

  Widget _child(Color color) {
    final textStyle = TextStyle(
      fontSize:      widget.textSize,
      fontWeight:    FontWeight.w700,
      color:         color,
      letterSpacing: 0.1,
    );

    if (widget.isLoading) {
      return SizedBox(
        width:  20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }

    final hasLeadingIcon  = widget.icon         != null;
    final hasTrailingIcon = widget.trailingIcon != null;

    if (!hasLeadingIcon && !hasTrailingIcon) {
      return Text(widget.label, style: textStyle);
    }

    return Row(
      mainAxisSize:      MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (hasLeadingIcon) ...[
          Icon(widget.icon, size: 19, color: color),
          const SizedBox(width: AppSizes.sm),
        ],
        Text(widget.label, style: textStyle),
        if (hasTrailingIcon) ...[
          const SizedBox(width: AppSizes.sm),
          Icon(widget.trailingIcon, size: 17, color: color),
        ],
      ],
    );
  }
}