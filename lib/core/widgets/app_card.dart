import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AppCard
//  Reusable card container used throughout the app.
//  Handles light/dark surface color, border, shadow, and optional tap.
// ─────────────────────────────────────────────────────────────────────────────

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderRadius,
    this.onTap,
  });

  final Widget                child;
  final EdgeInsetsGeometry?   padding;
  final EdgeInsetsGeometry?   margin;
  final Color?                color;
  final BorderRadius?         borderRadius;
  final VoidCallback?         onTap;

  @override
  Widget build(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final radius  = borderRadius ?? BorderRadius.circular(16);
    final bgColor = color ??
        (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);

    final decoration = BoxDecoration(
      color:        bgColor,
      borderRadius: radius,
      border: Border.all(
        color: isDark
            ? AppColors.borderDark.withOpacity(0.5)
            : AppColors.borderLight.withOpacity(0.7),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color:      Colors.black.withOpacity(isDark ? 0.16 : 0.04),
          blurRadius: 10,
          offset:     const Offset(0, 3),
        ),
      ],
    );

    if (onTap != null) {
      return Padding(
        padding: margin ?? EdgeInsets.zero,
        child: Material(
          color:        bgColor,
          borderRadius: radius,
          child: InkWell(
            onTap:        onTap,
            borderRadius: radius,
            child: Ink(
              decoration: decoration,
              child: Padding(
                padding: padding ?? const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      margin:     margin,
      padding:    padding ?? const EdgeInsets.all(16),
      decoration: decoration,
      child:      child,
    );
  }
}