// lib/features/lost_items/presentation/screens/lost_items_screen.dart
//
// UPDATED — Full list screen with:
//  • LostItemStatus filter chips (sticky) + "Has Reward" toggle
//  • Sort bottom sheet
//  • Shimmer skeleton loaders
//  • Pull-to-refresh
//  • Empty state per filter with contextual message
//  • Stats subtitle (filtered / total)
//  • FAB "Report Lost Item"
//
// Place at: lib/features/lost_items/presentation/screens/lost_items_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../domain/lost_item_model.dart';
import '../widgets/lost_item_card.dart';
import '../../../search/presentation/screens/search_screen.dart';
import '../../../posts/presentation/screens/create_post_screen.dart';

class LostItemsScreen extends StatefulWidget {
  const LostItemsScreen({super.key});

  @override
  State<LostItemsScreen> createState() => _LostItemsScreenState();
}

class _LostItemsScreenState extends State<LostItemsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<LostItem> _allItems = [];
  List<LostItem> _filteredItems = [];
  LostItemStatus? _activeFilter; // null = All
  String _sortBy = 'newest';
  bool _rewardOnly = false;
  bool _isLoading = true;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    if (mounted && !_isLoading) setState(() => _isLoading = true);
    
    try {
      final response = await Supabase.instance.client
          .from('lost_items')
          .select()
          .order('dateLost', ascending: false);

      final items = response.map((json) => LostItem.fromJson(json)).toList();

      if (mounted) {
        setState(() {
          _allItems = items;
          _applyFilters();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching lost items: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onRefresh() async {
    await _loadItems();
  }

  // ── Filtering & Sorting ───────────────────────────────────────────────────

  void _applyFilters() {
    var items = List<LostItem>.from(_allItems);

    if (_activeFilter != null) {
      items = items.where((i) => i.lostStatus == _activeFilter).toList();
    }
    if (_rewardOnly) {
      items = items.where((i) => i.reward != null).toList();
    }

    switch (_sortBy) {
      case 'newest':
        items.sort((a, b) => b.dateLost.compareTo(a.dateLost));
        break;
      case 'oldest':
        items.sort((a, b) => a.dateLost.compareTo(b.dateLost));
        break;
      case 'category':
        items.sort((a, b) => a.category.compareTo(b.category));
        break;
      case 'reward':
        items.sort((a, b) {
          final ra = a.reward ?? '';
          final rb = b.reward ?? '';
          return rb.compareTo(ra);
        });
        break;
    }

    setState(() => _filteredItems = items);
  }

  void _setFilter(LostItemStatus? filter) {
    setState(() => _activeFilter = filter);
    _applyFilters();
  }

  void _openSort(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SortSheet(
        current: _sortBy,
        isDark: isDark,
        accentColor: AppColors.lostColor,
        options: const {
          'newest': 'Newest First',
          'oldest': 'Oldest First',
          'category': 'By Category',
          'reward': 'Highest Reward First',
        },
        onSelect: (v) {
          setState(() => _sortBy = v);
          _applyFilters();
        },
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      appBar: _buildAppBar(isDark),
      body: Column(
        children: [
          _buildFilterChips(isDark),
          _buildStatsRow(isDark),
          Expanded(
            child: _isLoading
                ? _SkeletonList(
                    count: 5,
                    isDark: isDark,
                    accentColor: AppColors.lostColor,
                  )
                : RefreshIndicator(
                    onRefresh: _onRefresh,
                    color: AppColors.lostColor,
                    child: _filteredItems.isEmpty
                        ? _buildEmptyState(isDark)
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                            itemCount: _filteredItems.length,
                            itemBuilder: (_, i) => LostItemCard(
                              key: ValueKey(_filteredItems[i].id),
                              item: _filteredItems[i],
                              animationIndex: i,
                            ),
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: _buildFab(),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      backgroundColor: AppColors.surface(isDark),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lost Items',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textHigh(isDark),
              letterSpacing: -0.3,
            ),
          ),
          Text(
            _isLoading
                ? 'Loading…'
                : '${_allItems.length} reports across campus',
            style: TextStyle(fontSize: 11, color: AppColors.textMid(isDark)),
          ),
        ],
      ),
      actions: [
        // Reward toggle
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() => _rewardOnly = !_rewardOnly);
            _applyFilters();
          },
          child: AnimatedContainer(
            duration: AppSizes.durationFast,
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              color: _rewardOnly
                  ? AppColors.gold.withOpacity(0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              border: Border.all(
                color: _rewardOnly
                    ? AppColors.gold.withOpacity(0.45)
                    : AppColors.softBorder(isDark),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 13,
                  color: _rewardOnly
                      ? AppColors.gold
                      : AppColors.textLow(isDark),
                ),
                const SizedBox(width: 4),
                Text(
                  'Reward',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _rewardOnly
                        ? AppColors.gold
                        : AppColors.textLow(isDark),
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.search_rounded, color: AppColors.textMid(isDark)),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          ),
        ),
        IconButton(
          icon: Icon(Icons.sort_rounded, color: AppColors.textMid(isDark)),
          onPressed: () => _openSort(isDark),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.8),
        child: Divider(height: 0.8, color: AppColors.divider(isDark)),
      ),
    );
  }

  // ── Filter Chips ──────────────────────────────────────────────────────────

  Widget _buildFilterChips(bool isDark) {
    final filters = <MapEntry<LostItemStatus?, String>>[
      const MapEntry(null, 'All'),
      const MapEntry(LostItemStatus.active, 'Active'),
      const MapEntry(LostItemStatus.matched, 'Matched'),
      const MapEntry(LostItemStatus.resolved, 'Resolved'),
    ];

    return Container(
      color: AppColors.surface(isDark),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: filters.map((entry) {
            final isSelected = _activeFilter == entry.key;
            final color = entry.key?.color ?? AppColors.lostColor;
            final count = entry.key == null
                ? _allItems.length
                : _allItems.where((i) => i.lostStatus == entry.key).length;

            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                _setFilter(entry.key);
              },
              child: AnimatedContainer(
                duration: AppSizes.durationFast,
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withOpacity(0.14)
                      : AppColors.surface2(isDark),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                  border: Border.all(
                    color: isSelected
                        ? color.withOpacity(0.4)
                        : AppColors.softBorder(isDark),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (entry.key != null) ...[
                      Icon(
                        entry.key!.icon,
                        size: 11,
                        color: isSelected ? color : AppColors.textMid(isDark),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      entry.value,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? color : AppColors.textMid(isDark),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withOpacity(0.2)
                            : AppColors.softBorder(isDark),
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusFull,
                        ),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? color : AppColors.textLow(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Stats Row ─────────────────────────────────────────────────────────────

  Widget _buildStatsRow(bool isDark) {
    if (_isLoading) return const SizedBox.shrink();
    final isFiltered = _activeFilter != null || _rewardOnly;
    final rewardCount = _allItems.where((i) => i.reward != null).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 2),
      child: Row(
        children: [
          Text(
            isFiltered
                ? '${_filteredItems.length} of ${_allItems.length} items'
                : '${_filteredItems.length} items',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMid(isDark),
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isFiltered) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                setState(() {
                  _activeFilter = null;
                  _rewardOnly = false;
                });
                _applyFilters();
              },
              child: Text(
                'Clear filters',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.lostColor,
                ),
              ),
            ),
          ],
          const Spacer(),
          // Reward count badge
          if (!_rewardOnly && rewardCount > 0)
            GestureDetector(
              onTap: () {
                setState(() => _rewardOnly = true);
                _applyFilters();
              },
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_rounded,
                    size: 11,
                    color: AppColors.gold,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '$rewardCount with reward',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.gold,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              _sortLabel,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textLow(isDark),
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  String get _sortLabel {
    switch (_sortBy) {
      case 'newest':
        return 'Newest first';
      case 'oldest':
        return 'Oldest first';
      case 'category':
        return 'By category';
      case 'reward':
        return 'Highest reward';
      default:
        return '';
    }
  }

  // ── Empty State ───────────────────────────────────────────────────────────

  Widget _buildEmptyState(bool isDark) {
    final isRewardEmpty = _rewardOnly && _activeFilter == null;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.55,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.lostColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  isRewardEmpty
                      ? Icons.workspace_premium_outlined
                      : Icons.search_off_rounded,
                  size: 32,
                  color: AppColors.lostColor,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isRewardEmpty
                    ? 'No rewarded items'
                    : _activeFilter != null
                    ? 'No ${_activeFilter!.label} items'
                    : 'No lost items yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textHigh(isDark),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isRewardEmpty
                    ? 'No one has offered a reward yet.'
                    : _activeFilter != null
                    ? 'Try a different filter or check back later.'
                    : 'Lost something? Report it so others can help!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMid(isDark),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              if (_activeFilter != null || _rewardOnly)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _activeFilter = null;
                      _rewardOnly = false;
                    });
                    _applyFilters();
                  },
                  child: Text(
                    'Clear filters',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.lostColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── FAB ───────────────────────────────────────────────────────────────────

  Widget _buildFab() {
    return FloatingActionButton.extended(
      onPressed: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreatePostScreen()),
        );
      },
      icon: const Icon(Icons.add_rounded, size: 20),
      label: const Text(
        'Report Lost',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
      backgroundColor: AppColors.lostColor,
      foregroundColor: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sort Sheet (reused from found_items_screen — keep in core/widgets if shared)
// ─────────────────────────────────────────────────────────────────────────────

class _SortSheet extends StatelessWidget {
  const _SortSheet({
    required this.current,
    required this.isDark,
    required this.accentColor,
    required this.options,
    required this.onSelect,
  });

  final String current;
  final bool isDark;
  final Color accentColor;
  final Map<String, String> options;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.softBorder(isDark),
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
            ),
          ),
          Text(
            'Sort by',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textHigh(isDark),
            ),
          ),
          const SizedBox(height: 12),
          ...options.entries.map((entry) {
            final isSelected = current == entry.key;
            return InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                Navigator.pop(context);
                onSelect(entry.key);
              },
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              child: AnimatedContainer(
                duration: AppSizes.durationFast,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? accentColor.withOpacity(0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.value,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? accentColor
                              : AppColors.textHigh(isDark),
                        ),
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_rounded, size: 18, color: accentColor),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shimmer Skeleton (mirrors found_items_screen — move to core/widgets if shared)
// ─────────────────────────────────────────────────────────────────────────────

class _SkeletonList extends StatefulWidget {
  const _SkeletonList({
    required this.count,
    required this.isDark,
    required this.accentColor,
  });
  final int count;
  final bool isDark;
  final Color accentColor;

  @override
  State<_SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<_SkeletonList>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerCtrl;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _shimmer = CurvedAnimation(parent: _shimmerCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, __) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.count,
        itemBuilder: (_, __) =>
            _SkeletonCard(isDark: widget.isDark, shimmerValue: _shimmer.value),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.isDark, required this.shimmerValue});
  final bool isDark;
  final double shimmerValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.cardGap),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.softBorder(isDark)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _shimmerBox(46, 46, isDark, radius: 12),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: _shimmerBox(14, double.infinity, isDark)),
                    const SizedBox(width: 40),
                    _shimmerBox(14, 60, isDark),
                  ],
                ),
                const SizedBox(height: 8),
                _shimmerBox(11, 100, isDark),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _shimmerBox(11, 70, isDark),
                    const Spacer(),
                    _shimmerBox(11, 50, isDark),
                    const SizedBox(width: 8),
                    _shimmerBox(11, 35, isDark),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerBox(double h, double w, bool isDark, {double radius = 6}) {
    final lo = AppColors.surface2(isDark);
    final hi = isDark
        ? AppColors.surfaceDark.withOpacity(0.7)
        : Colors.grey.withOpacity(0.15);
    final t = (shimmerValue * 2).clamp(0.0, 1.0) > 1.0
        ? 2.0 - shimmerValue * 2
        : shimmerValue * 2;
    return Container(
      height: h,
      width: w == double.infinity ? null : w,
      decoration: BoxDecoration(
        color: Color.lerp(lo, hi, t),
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
