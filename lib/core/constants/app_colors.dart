// lib/core/constants/app_colors.dart
//
// UPDATED — single source of truth for every colour used across TraceIt.
// All adaptive helpers accept [isDark] so widgets never import ThemeData
// just for a colour decision.
//
// Colour philosophy:
//   • Found items  → Emerald green  (positive, safe, resolved)
//   • Lost items   → Deep orange    (urgent, attention)
//   • Authority    → Teal           (institutional, trusted)
//   • Brand        → Indigo blue    (primary actions)
//   • Surfaces     → Warm near-white / near-black (never pure #FFF or #000)

import 'package:flutter/material.dart';

abstract class AppColors {
  AppColors._();

  // ══════════════════════════════════════════════════════════════════════════
  // Brand / Primary
  // ══════════════════════════════════════════════════════════════════════════

  /// Primary brand colour — used for primary buttons, links, focus rings.
  static const Color primary = Color(0xFF2563EB); // Indigo-600

  /// Hover shade of primary.
  static const Color primaryHover = Color(0xFF1D4ED8); // Indigo-700

  // ══════════════════════════════════════════════════════════════════════════
  // Feature Colours
  // ══════════════════════════════════════════════════════════════════════════

  /// Accent colour for Found items — emerald green.
  static const Color foundColor = Color(0xFF059669); // Emerald-600

  /// Accent colour for Lost items — deep orange.
  static const Color lostColor = Color(0xFFEA580C); // Orange-600

  /// Colour for resolved / handed-over state.
  static const Color resolvedColor = Color(0xFF16A34A); // Green-600

  /// Teal — used for authority banners, submission flows.
  static const Color teal = Color(0xFF0D9488); // Teal-600

  // ══════════════════════════════════════════════════════════════════════════
  // Semantic Colours
  // ══════════════════════════════════════════════════════════════════════════

  /// Amber — verification hints, pending states.
  static const Color warning = Color(0xFFF59E0B); // Amber-400

  /// Red — error messages, rejected claims.
  static const Color error = Color(0xFFDC2626); // Red-600

  /// Sky blue — informational banners, identity reveal.
  static const Color info = Color(0xFF0EA5E9); // Sky-500

  /// Soft green — success toasts, confirmed states.
  static const Color success = Color(0xFF22C55E); // Green-500

  static const Color gold = Color(0xFFFFD700);

  // ══════════════════════════════════════════════════════════════════════════
  // Gradients
  // ══════════════════════════════════════════════════════════════════════════

  /// Two-stop gradient for Found item icons and headers.
  static const List<Color> foundGradient = [
    Color(0xFF059669), // Emerald-600
    Color(0xFF0D9488), // Teal-600
  ];

  /// Two-stop gradient for Lost item icons and headers.
  static const List<Color> lostGradient = [
    Color(0xFFEA580C), // Orange-600
    Color(0xFFD97706), // Amber-600
  ];

  /// Gradient for primary action buttons when brand gradient is desired.
  static const List<Color> primaryGradient = [
    Color(0xFF2563EB), // Indigo-600
    Color(0xFF7C3AED), // Violet-600
  ];

  /// Teal gradient for authority / security flows.
  static const List<Color> authorityGradient = [
    Color(0xFF0D9488), // Teal-600
    Color(0xFF0284C7), // Sky-600
  ];

  // ══════════════════════════════════════════════════════════════════════════
  // Surface — Light Mode
  // ══════════════════════════════════════════════════════════════════════════

  /// Base page background — warm off-white.
  static const Color bgLight = Color(0xFFF9FAFB); // Gray-50

  /// Card / sheet surface — pure white.
  static const Color surfaceLight = Color(0xFFFFFFFF);

  /// Slightly off surface — used for inner cards inside a white card.
  static const Color surface2Light = Color(0xFFF3F4F6); // Gray-100

  /// Input field fill — very light gray.
  static const Color inputFillLight = Color(0xFFF9FAFB);

  // ══════════════════════════════════════════════════════════════════════════
  // Surface — Dark Mode
  // ══════════════════════════════════════════════════════════════════════════

  /// Base page background dark.
  static const Color bgDark = Color(0xFF0F0F0F);

  /// Card / sheet surface dark.
  static const Color surfaceDark = Color(0xFF1C1C1E);

  /// Inner card surface dark.
  static const Color surface2Dark = Color(0xFF2C2C2E);

  /// Input field fill dark.
  static const Color inputFillDark = Color(0xFF1C1C1E);

  // ══════════════════════════════════════════════════════════════════════════
  // Adaptive Helpers — choose based on [isDark]
  // ══════════════════════════════════════════════════════════════════════════

  // ── Text ──────────────────────────────────────────────────────────────

  /// High-emphasis text (headings, primary labels).
  static Color textHigh(bool isDark) =>
      isDark ? const Color(0xFFF2F2F7) : const Color(0xFF111827);

  /// Mid-emphasis text (secondary labels, metadata).
  static Color textMid(bool isDark) =>
      isDark ? const Color(0xFFAEAEB2) : const Color(0xFF6B7280);

  /// Low-emphasis text (hints, placeholders, timestamps).
  static Color textLow(bool isDark) =>
      isDark ? const Color(0xFF636366) : const Color(0xFF9CA3AF);

  /// Primary text color for light mode.
  static const Color textPrimary = Color(0xFF111827); // Gray-900

  /// Primary text color for dark mode.
  static const Color textPrimaryDark = Color(0xFFF2F2F7); // Gray-50

  /// Secondary text color for light mode.
  static const Color textSecondary = Color(0xFF6B7280); // Gray-500

  /// Secondary text color for dark mode.
  static const Color textSecondaryDark = Color(0xFFAEAEB2); // Gray-400

  /// Tertiary text color for light mode (hints, placeholders).
  static const Color textTertiary = Color(0xFF9CA3AF); // Gray-400

  /// Tertiary text color for dark mode (hints, placeholders).
  static const Color textTertiaryDark = Color(0xFF636366); // Gray-600

  /// Inverse text color (white on dark, black on light).
  static const Color textInverse = Color(0xFFFFFFFF);

  /// Light variant of primary color.
  static const Color primaryLight = Color(0xFF3B82F6); // Indigo-500

  /// Light border color.
  static const Color borderLight = Color(0xFFD1D5DB); // Gray-300

  /// Dark border color.
  static const Color borderDark = Color(0xFF3A3A3C); // Gray-700

  /// Light divider color.
  static const Color dividerLight = Color(0xFFE5E7EB); // Gray-200

  /// Dark divider color.
  static const Color dividerDark = Color(0xFF38383A); // Gray-800

  // ── Surfaces ──────────────────────────────────────────────────────────

  /// Page-level background.
  static Color bg(bool isDark) => isDark ? bgDark : bgLight;

  /// Primary card / sheet surface.
  static Color surface(bool isDark) => isDark ? surfaceDark : surfaceLight;

  /// Secondary inner surface.
  static Color surface2(bool isDark) => isDark ? surface2Dark : surface2Light;

  /// Input field fill.
  static Color inputFill(bool isDark) =>
      isDark ? inputFillDark : inputFillLight;

  // ── Borders & Dividers ────────────────────────────────────────────────

  /// Subtle divider between sections.
  static Color divider(bool isDark) =>
      isDark ? const Color(0xFF38383A) : const Color(0xFFE5E7EB);

  /// Soft border for cards, inputs, chips.
  static Color softBorder(bool isDark) =>
      isDark ? const Color(0xFF3A3A3C) : const Color(0xFFD1D5DB);

  // ── Overlays ──────────────────────────────────────────────────────────

  /// Semi-transparent scrim for modals / bottom sheets.
  static Color scrim(bool isDark) => isDark ? Colors.black54 : Colors.black38;

  // ══════════════════════════════════════════════════════════════════════════
  // Role Colours (mirrors UserRole.color — kept here for quick access)
  // ══════════════════════════════════════════════════════════════════════════

  static const Color roleStudent = Color(0xFF0284C7); // Sky-600
  static const Color roleStaff = Color(0xFF7C3AED); // Violet-600
  static const Color roleAdmin = Color(0xFFD97706); // Amber-600
  static const Color roleSecurity = Color(0xFF059669); // Emerald-600

  // ══════════════════════════════════════════════════════════════════════════
  // Claim Status Colours (mirrors ClaimStatus.color — quick access)
  // ══════════════════════════════════════════════════════════════════════════

  static const Color statusUnclaimed = Color(0xFF6B7280); // Gray
  static const Color statusPending = Color(0xFFF59E0B); // Amber
  static const Color statusVerified = Color(0xFF16A34A); // Green
  static const Color statusHandedOver = Color(0xFF10B981); // Emerald

  // ══════════════════════════════════════════════════════════════════════════
  // Shimmer / Skeleton
  // ══════════════════════════════════════════════════════════════════════════

  static Color shimmerBase(bool isDark) =>
      isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E7EB);

  static Color shimmerHighlight(bool isDark) =>
      isDark ? const Color(0xFF3A3A3C) : const Color(0xFFF3F4F6);
}
