// lib/core/widgets/filter_bottom_sheet.dart
//
// FIXED & REWRITTEN — was illegally appended into app_theme.dart.
//
// Bugs fixed:
//   1. `FilterState.categories` / `.zones` were `List<String>` in one version
//      and `Set<String>` in another. Unified to `Set<String>` (no duplicates).
//   2. `FilterDateRange` had two incompatible definitions (anytime/today/…
//      vs all/day/threeDays/…). Unified to: anytime, today, thisWeek, thisMonth.
//   3. `AppSizes.radiusXl2` does not exist → corrected to `AppSizes.radius2Xl`.
//   4. `FilterSort` was referenced but never defined → defined here.
//   5. `FilterItemType` was referenced but never defined → defined here.
//   6. `FilterState.empty` was a const-field in one place and a method in
//      another → unified as `static const FilterState empty = FilterState()`.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../constants/app_strings.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Enums
// ─────────────────────────────────────────────────────────────────────────────

enum FilterItemType { lost, found }

enum FilterSort {
  newest,
  oldest,
  category,
  location;

  String get label {
    switch (this) {
      case FilterSort.newest:   return 'Newest first';
      case FilterSort.oldest:   return 'Oldest first';
      case FilterSort.category: return 'By category';
      case FilterSort.location: return 'By location';
    }
  }
}

enum FilterDateRange {
  anytime,
  today,
  thisWeek,
  thisMonth;

  String get label {
    switch (this) {
      case FilterDateRange.anytime:   return 'Anytime';
      case FilterDateRange.today:     return 'Today';
      case FilterDateRange.thisWeek:  return 'This week';
      case FilterDateRange.thisMonth: return 'This month';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FilterState
// ─────────────────────────────────────────────────────────────────────────────

class FilterState {
  const FilterState({
    this.sort           = FilterSort.newest,
    this.status         = 'All',
    this.categories     = const <String>{},
    this.zones          = const <String>{},
    this.dateRange      = FilterDateRange.anytime,
  });

  final FilterSort       sort;
  final String           status;
  final Set<String>      categories;
  final Set<String>      zones;
  final FilterDateRange  dateRange;

  static const FilterState empty = FilterState();

  int get activeCount {
    int n = 0;
    if (sort != FilterSort.newest) n++;
    if (status != 'All') n++;
    n += categories.length;
    n += zones.length;
    if (dateRange != FilterDateRange.anytime) n++;
    return n;
  }

  FilterState copyWith({
    FilterSort?      sort,
    String?          status,
    Set<String>?     categories,
    Set<String>?     zones,
    FilterDateRange? dateRange,
  }) => FilterState(
    sort:       sort       ?? this.sort,
    status:     status     ?? this.status,
    categories: categories ?? this.categories,
    zones:      zones      ?? this.zones,
    dateRange:  dateRange  ?? this.dateRange,
  );

  bool matchesCategory(String itemCategory) =>
      categories.isEmpty || categories.contains(itemCategory);

  bool matchesZone(String itemZone) =>
      zones.isEmpty || zones.contains(itemZone);

  bool matchesStatus(String itemStatus, {required bool isLost}) {
    if (status == 'All') return true;
    if (isLost) {
      if (status == 'Active') return itemStatus == 'active';
      if (status == 'Resolved') return itemStatus == 'resolved';
    } else {
      if (status == 'Unclaimed') return itemStatus == 'unclaimed';
      if (status == 'Claimed') return itemStatus == 'claimed';
    }
    return true;
  }

  bool matchesDate(DateTime itemDate) {
    final now = DateTime.now();
    switch (dateRange) {
      case FilterDateRange.anytime:
        return true;
      case FilterDateRange.today:
        return itemDate.year == now.year &&
            itemDate.month == now.month &&
            itemDate.day == now.day;
      case FilterDateRange.thisWeek:
        return now.difference(itemDate).inDays < 7;
      case FilterDateRange.thisMonth:
        return itemDate.year == now.year && itemDate.month == now.month;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FilterBottomSheet
// ─────────────────────────────────────────────────────────────────────────────

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.current,
    required this.type,
  });

  final FilterState current;
  final FilterItemType type;

  static Future<FilterState?> show(
    BuildContext context, {
    required FilterState current,
    required FilterItemType type,
  }) {
    return showModalBottomSheet<FilterState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterBottomSheet(current: current, type: type),
    );
  }

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet>
    with SingleTickerProviderStateMixin {
  late FilterState _draft;
  late final AnimationController _ctrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _draft = widget.current;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..forward();
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  List<String> get _statusOptions => widget.type == FilterItemType.lost
      ? ['All', 'Active', 'Resolved']
      : ['All', 'Unclaimed', 'Claimed'];

  Color get _accent => widget.type == FilterItemType.lost
      ? AppColors.lostColor
      : AppColors.foundColor;

  void _toggleSet(
    Set<String> current,
    String value,
    void Function(Set<String>) update,
  ) {
    HapticFeedback.selectionClick();
    final next = Set<String>.from(current);
    next.contains(value) ? next.remove(value) : next.add(value);
    update(next);
  }

  void _reset() {
    HapticFeedback.selectionClick();
    setState(() => _draft = FilterState.empty);
  }

  void _apply() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(_draft);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return FadeTransition(
      opacity: _fade,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSizes.radius2Xl),
          ),
          border: Border.all(
            color: (isDark ? AppColors.borderDark : AppColors.borderLight)
                .withOpacity(0.6),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _handle(isDark),
            _header(isDark),
            Divider(height: 1, color: AppColors.divider(isDark)),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sortSection(isDark),
                    _sep(isDark),
                    _statusSection(isDark),
                    _sep(isDark),
                    _dateSection(isDark),
                    _sep(isDark),
                    _categorySection(isDark),
                    _sep(isDark),
                    _zoneSection(isDark),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            _actionBar(isDark),
          ],
        ),
      ),
    );
  }

  Widget _handle(bool isDark) => Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 4),
        child: Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      );

  Widget _header(bool isDark) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 8, 10),
        child: Row(
          children: [
            Text(
              'Filters & Sort',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            if (_draft.activeCount > 0)
              Container(
                margin: const EdgeInsets.only(right: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  '${_draft.activeCount} active',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ),
            TextButton(
              onPressed: _reset,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
                textStyle:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
      );

  Widget _sep(bool isDark) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Divider(height: 1, color: AppColors.divider(isDark)),
      );

  Widget _sectionLabel(String text, bool isDark) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: AppColors.textMid(isDark),
          ),
        ),
      );

  Widget _sortSection(bool isDark) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('SORT BY', isDark),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in FilterSort.values)
                _Chip(
                  label: s.label,
                  selected: _draft.sort == s,
                  accent: _accent,
                  isDark: isDark,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _draft = _draft.copyWith(sort: s));
                  },
                ),
            ],
          ),
        ],
      );

  Widget _statusSection(bool isDark) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('STATUS', isDark),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _statusOptions)
                _Chip(
                  label: s,
                  selected: _draft.status == s,
                  accent: _accent,
                  isDark: isDark,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _draft = _draft.copyWith(status: s));
                  },
                ),
            ],
          ),
        ],
      );

  Widget _dateSection(bool isDark) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('DATE', isDark),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in FilterDateRange.values)
                _Chip(
                  label: d.label,
                  selected: _draft.dateRange == d,
                  accent: _accent,
                  isDark: isDark,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _draft = _draft.copyWith(dateRange: d));
                  },
                ),
            ],
          ),
        ],
      );

  Widget _categorySection(bool isDark) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('CATEGORY', isDark),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cat in AppStrings.itemCategories.where((c) => c != 'All'))
                _Chip(
                  label: cat,
                  selected: _draft.categories.contains(cat),
                  accent: _accent,
                  isDark: isDark,
                  onTap: () => _toggleSet(
                    _draft.categories,
                    cat,
                    (s) => setState(() => _draft = _draft.copyWith(categories: s)),
                  ),
                ),
            ],
          ),
        ],
      );

  Widget _zoneSection(bool isDark) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('CAMPUS ZONE', isDark),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final zone in AppStrings.campusZones)
                _Chip(
                  label: zone,
                  selected: _draft.zones.contains(zone),
                  accent: _accent,
                  isDark: isDark,
                  onTap: () => _toggleSet(
                    _draft.zones,
                    zone,
                    (s) => setState(() => _draft = _draft.copyWith(zones: s)),
                  ),
                ),
            ],
          ),
        ],
      );

  Widget _actionBar(bool isDark) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottom),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        border: Border(top: BorderSide(color: AppColors.divider(isDark))),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 48),
                side: BorderSide(color: AppColors.softBorder(isDark)),
                foregroundColor: AppColors.textHigh(isDark),
              ),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _apply,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: _accent,
                foregroundColor: Colors.white,
              ),
              child: Text(
                _draft.activeCount == 0
                    ? 'Show All'
                    : 'Apply (${_draft.activeCount})',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _Chip
// ─────────────────────────────────────────────────────────────────────────────

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? accent.withOpacity(0.12)
              : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          border: Border.all(
            color: selected ? accent : AppColors.softBorder(isDark),
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accent : AppColors.textMid(isDark),
          ),
        ),
      ),
    );
  }
}