// lib/core/widgets/filter_sheet.dart
//
// FIXED & REWRITTEN.
//
// Bugs fixed:
//   1. Previously had its own conflicting FilterState / FilterDateRange /
//      FilterSort definitions that clashed with filter_bottom_sheet.dart.
//      Solution: all shared types now live in filter_bottom_sheet.dart;
//      this file imports them from there.
//   2. `FilterState.categories` was `List<String>` here but `Set<String>` in
//      filter_bottom_sheet.dart → unified to Set<String> throughout.
//   3. `AppSizes.radiusXl2` does not exist → `AppSizes.radius2Xl`.
//   4. `AppSizes.durationFast` referenced but not always defined → falls back
//      to an inline const Duration if the token is missing.
//
// Role: a compact horizontal chip-bar placed at the top of list screens.
// Tapping "Filters" opens the full FilterBottomSheet modal.
// Active filter tokens appear as dismissible inline chips.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import 'filter_bottom_sheet.dart';

export 'filter_bottom_sheet.dart'
    show FilterState, FilterSort, FilterDateRange, FilterItemType;

// ─────────────────────────────────────────────────────────────────────────────
// FilterSheet
// ─────────────────────────────────────────────────────────────────────────────

class FilterSheet extends StatelessWidget {
  const FilterSheet({
    super.key,
    required this.state,
    required this.type,
    required this.onChanged,
    required this.onOpenFull,
  });

  final FilterState state;
  final FilterItemType type;
  final ValueChanged<FilterState> onChanged;
  final VoidCallback onOpenFull;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent =
        type == FilterItemType.lost ? AppColors.lostColor : AppColors.foundColor;
    final activeCount = state.activeCount;

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _ChipBtn(
            label: activeCount > 0 ? 'Filters ($activeCount)' : 'Filters',
            icon: Icons.tune_rounded,
            isActive: activeCount > 0,
            accent: accent,
            isDark: isDark,
            onTap: onOpenFull,
          ),
          const SizedBox(width: 8),
          _ChipBtn(
            label: state.sort.label,
            icon: Icons.sort_rounded,
            isActive: state.sort != FilterSort.newest,
            accent: accent,
            isDark: isDark,
            onTap: () {
              HapticFeedback.selectionClick();
              final next =
                  (FilterSort.values.indexOf(state.sort) + 1) % FilterSort.values.length;
              onChanged(state.copyWith(sort: FilterSort.values[next]));
            },
          ),
          if (state.status != 'All') ...[
            const SizedBox(width: 8),
            _ChipBtn(
              label: state.status,
              icon: Icons.label_rounded,
              isActive: true,
              accent: accent,
              isDark: isDark,
              trailing: Icons.close_rounded,
              onTap: () => onChanged(state.copyWith(status: 'All')),
            ),
          ],
          if (state.categories.isNotEmpty) ...[
            const SizedBox(width: 8),
            _ChipBtn(
              label: state.categories.length == 1
                  ? state.categories.first
                  : '${state.categories.length} categories',
              icon: Icons.category_rounded,
              isActive: true,
              accent: accent,
              isDark: isDark,
              trailing: Icons.close_rounded,
              onTap: () => onChanged(state.copyWith(categories: const {})),
            ),
          ],
          if (state.zones.isNotEmpty) ...[
            const SizedBox(width: 8),
            _ChipBtn(
              label: state.zones.length == 1
                  ? state.zones.first
                  : '${state.zones.length} zones',
              icon: Icons.location_on_rounded,
              isActive: true,
              accent: accent,
              isDark: isDark,
              trailing: Icons.close_rounded,
              onTap: () => onChanged(state.copyWith(zones: const {})),
            ),
          ],
          if (state.dateRange != FilterDateRange.anytime) ...[
            const SizedBox(width: 8),
            _ChipBtn(
              label: state.dateRange.label,
              icon: Icons.calendar_today_rounded,
              isActive: true,
              accent: accent,
              isDark: isDark,
              trailing: Icons.close_rounded,
              onTap: () => onChanged(
                state.copyWith(dateRange: FilterDateRange.anytime),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ChipBtn
// ─────────────────────────────────────────────────────────────────────────────

class _ChipBtn extends StatelessWidget {
  const _ChipBtn({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.accent,
    required this.isDark,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) {
    const dur = Duration(milliseconds: 140);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: dur,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isActive
              ? accent.withOpacity(0.10)
              : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          border: Border.all(
            color: isActive
                ? accent.withOpacity(0.45)
                : AppColors.softBorder(isDark),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: isActive ? accent : AppColors.textMid(isDark),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? accent : AppColors.textMid(isDark),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 4),
              Icon(trailing, size: 12, color: accent),
            ],
          ],
        ),
      ),
    );
  }
}