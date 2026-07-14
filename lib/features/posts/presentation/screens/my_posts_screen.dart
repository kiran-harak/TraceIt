
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../lost_items/data/dummy_lost_items.dart';
import '../../../lost_items/domain/lost_item_model.dart';
import '../../../found_items/data/dummy_found_items.dart';
import '../../../found_items/domain/found_item_model.dart';
import '../../../lost_items/presentation/screens/lost_item_detail_screen.dart';
import '../../../found_items/presentation/screens/found_item_detail_screen.dart';

// ── Screen ────────────────────────────────────────────────────────────────

class MyPostsScreen extends StatefulWidget {
  const MyPostsScreen({super.key});

  @override
  State<MyPostsScreen> createState() => _MyPostsScreenState();
}

class _MyPostsScreenState extends State<MyPostsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Simulate "my" posts — first 3 from each list
  late List<LostItem> _myLost;
  late List<FoundItem> _myFound;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _myLost = DummyLostItems.all
        .where((i) => i.reporterName == 'Karan Mehta' || i.lostStatus == LostItemStatus.active)
        .take(4)
        .toList();
    _myFound = DummyFoundItems.all
        .where((i) => i.reporterName == 'Priya Sharma' || i.status == 'unclaimed')
        .take(3)
        .toList();
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<LostItem> get _activeLost =>
      _myLost.where((i) => i.isActive).toList();
  List<LostItem> get _resolvedLost =>
      _myLost.where((i) => i.isResolved).toList();
  List<FoundItem> get _activeFound =>
      _myFound.where((i) => i.isUnclaimed).toList();
  List<FoundItem> get _resolvedFound =>
      _myFound.where((i) => i.isClaimed).toList();

  int get _activeCount => _activeLost.length + _activeFound.length;
  int get _resolvedCount => _resolvedLost.length + _resolvedFound.length;

  // ── Actions ──────────────────────────────────────────────────────────────

  void _markLostResolved(LostItem item) {
    HapticFeedback.mediumImpact();
    setState(() {
      final i = _myLost.indexOf(item);
      if (i != -1) {
        _myLost[i] = item.copyWith(lostStatus: LostItemStatus.resolved);
      }
    });
    _showSuccess(AppStrings.successMarkedResolved);
  }

  void _markFoundClaimed(FoundItem item) {
    HapticFeedback.mediumImpact();
    setState(() {
      final i = _myFound.indexOf(item);
      if (i != -1) {
        _myFound[i] = item.copyWith(status: 'claimed');
      }
    });
    _showSuccess(AppStrings.successMarkedClaimed);
  }

  void _deleteLost(LostItem item) {
    showDialog(
      context: context,
      builder: (_) => _DeleteDialog(
        onConfirm: () {
          setState(() => _myLost.removeWhere((i) => i.id == item.id));
          _showSuccess(AppStrings.successDeleted);
        },
      ),
    );
  }

  void _deleteFound(FoundItem item) {
    showDialog(
      context: context,
      builder: (_) => _DeleteDialog(
        onConfirm: () {
          setState(() => _myFound.removeWhere((i) => i.id == item.id));
          _showSuccess(AppStrings.successDeleted);
        },
      ),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _goToLostDetail(LostItem item) => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => LostItemDetailScreen(item: item),
          transitionsBuilder: (_, anim, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0), end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );

  void _goToFoundDetail(FoundItem item) => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => FoundItemDetailScreen(item: item),
          transitionsBuilder: (_, anim, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0), end: Offset.zero,
            ).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(AppStrings.myPosts),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabCtrl,
              isScrollable: false,
              tabs: [
                _CountTab(
                    label: AppStrings.active, count: _activeCount, isDark: isDark),
                _CountTab(
                    label: AppStrings.resolved, count: _resolvedCount, isDark: isDark),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _PostList(
            lostItems: _activeLost,
            foundItems: _activeFound,
            isResolved: false,
            isDark: isDark,
            onViewLost: _goToLostDetail,
            onViewFound: _goToFoundDetail,
            onResolveLost: _markLostResolved,
            onClaimFound: _markFoundClaimed,
            onDeleteLost: _deleteLost,
            onDeleteFound: _deleteFound,
          ),
          _PostList(
            lostItems: _resolvedLost,
            foundItems: _resolvedFound,
            isResolved: true,
            isDark: isDark,
            onViewLost: _goToLostDetail,
            onViewFound: _goToFoundDetail,
            onResolveLost: _markLostResolved,
            onClaimFound: _markFoundClaimed,
            onDeleteLost: _deleteLost,
            onDeleteFound: _deleteFound,
          ),
        ],
      ),
    );
  }
}

// ── Counted Tab Label ─────────────────────────────────────────────────────

class _CountTab extends StatelessWidget {
  const _CountTab({
    required this.label,
    required this.count,
    required this.isDark,
  });

  final String label;
  final int count;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Tab(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
}

// ── Post List ─────────────────────────────────────────────────────────────

class _PostList extends StatelessWidget {
  const _PostList({
    required this.lostItems,
    required this.foundItems,
    required this.isResolved,
    required this.isDark,
    required this.onViewLost,
    required this.onViewFound,
    required this.onResolveLost,
    required this.onClaimFound,
    required this.onDeleteLost,
    required this.onDeleteFound,
  });

  final List<LostItem> lostItems;
  final List<FoundItem> foundItems;
  final bool isResolved;
  final bool isDark;
  final void Function(LostItem) onViewLost;
  final void Function(FoundItem) onViewFound;
  final void Function(LostItem) onResolveLost;
  final void Function(FoundItem) onClaimFound;
  final void Function(LostItem) onDeleteLost;
  final void Function(FoundItem) onDeleteFound;

  bool get _isEmpty => lostItems.isEmpty && foundItems.isEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  isResolved
                      ? Icons.check_circle_outline_rounded
                      : Icons.inbox_outlined,
                  size: 36,
                  color: AppColors.primary.withOpacity(0.4),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isResolved
                    ? AppStrings.noResolvedPosts
                    : AppStrings.noActivePosts,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                isResolved
                    ? AppStrings.noResolvedPostsSub
                    : AppStrings.noActivePostsSub,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final allWidgets = <Widget>[];
    int idx = 0;
    for (final item in lostItems) {
      allWidgets.add(_PostCard(
        key: ValueKey('lost_${item.id}'),
        index: idx++,
        icon: item.icon,
        title: item.title,
        location: item.location,
        category: item.category,
        timeAgo: item.timeAgo,
        typeLabel: AppStrings.lost,
        typeColor: AppColors.lostColor,
        statusLabel: item.isActive ? AppStrings.statusActive : AppStrings.statusResolved,
        statusColor: item.isActive ? AppColors.lostColor : AppColors.resolvedColor,
        isDark: isDark,
        onView: () => onViewLost(item),
        onAction: item.isActive ? () => onResolveLost(item) : null,
        actionLabel: AppStrings.markResolved,
        onDelete: () => onDeleteLost(item),
      ));
    }
    for (final item in foundItems) {
      allWidgets.add(_PostCard(
        key: ValueKey('found_${item.id}'),
        index: idx++,
        icon: item.icon,
        title: item.title,
        location: item.location,
        category: item.category,
        timeAgo: item.timeAgo,
        typeLabel: AppStrings.found,
        typeColor: AppColors.foundColor,
        statusLabel: item.isUnclaimed ? AppStrings.statusUnclaimed : AppStrings.statusClaimed,
        statusColor: item.isUnclaimed ? AppColors.foundColor : AppColors.resolvedColor,
        isDark: isDark,
        onView: () => onViewFound(item),
        onAction: item.isUnclaimed ? () => onClaimFound(item) : null,
        actionLabel: AppStrings.markClaimed,
        onDelete: () => onDeleteFound(item),
      ));
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 8, 0, AppSizes.scrollBottomPadding),
      children: allWidgets,
    );
  }
}

// ── Post Card ─────────────────────────────────────────────────────────────

class _PostCard extends StatefulWidget {
  const _PostCard({
    super.key,
    required this.index,
    required this.icon,
    required this.title,
    required this.location,
    required this.category,
    required this.timeAgo,
    required this.typeLabel,
    required this.typeColor,
    required this.statusLabel,
    required this.statusColor,
    required this.isDark,
    required this.onView,
    required this.onDelete,
    this.onAction,
    this.actionLabel = '',
  });

  final int index;
  final IconData icon;
  final String title;
  final String location;
  final String category;
  final String timeAgo;
  final String typeLabel;
  final Color typeColor;
  final String statusLabel;
  final Color statusColor;
  final bool isDark;
  final VoidCallback onView;
  final VoidCallback onDelete;
  final VoidCallback? onAction;
  final String actionLabel;

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: AppSizes.durationMedium),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(
      Duration(milliseconds: 50 * widget.index.clamp(0, 6)),
      () { if (mounted) _ctrl.forward(); },
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          margin: const EdgeInsets.symmetric(
              horizontal: AppSizes.lg, vertical: AppSizes.xs),
          decoration: BoxDecoration(
            color: widget.isDark
                ? AppColors.surfaceDark
                : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(AppSizes.radiusXl),
            border: Border.all(
                color: AppColors.softBorder(widget.isDark), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withOpacity(widget.isDark ? 0.18 : 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header row ──────────────────────────────────────────
                Row(
                  children: [
                    Container(
                      width: AppSizes.iconBoxLg,
                      height: AppSizes.iconBoxLg,
                      decoration: BoxDecoration(
                        color: widget.typeColor.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: Icon(widget.icon,
                          size: 22, color: widget.typeColor),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.location_on_rounded,
                                  size: 11,
                                  color: widget.isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiary),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  widget.location,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: widget.isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondary,
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Delete button
                    GestureDetector(
                      onTap: widget.onDelete,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: const Icon(Icons.delete_outline_rounded,
                            size: 17, color: AppColors.error),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.sm),
                // ── Chips row ───────────────────────────────────────────
                Row(
                  children: [
                    _MiniChip(
                        label: widget.category,
                        color: widget.isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiary,
                        isDark: widget.isDark),
                    const SizedBox(width: 6),
                    _MiniChip(
                        label: widget.statusLabel,
                        color: widget.statusColor,
                        isDark: widget.isDark,
                        colored: true),
                    const Spacer(),
                    Text(
                      widget.timeAgo,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: widget.isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.sm),
                // ── Action row ──────────────────────────────────────────
                Row(
                  children: [
                    // View button
                    Expanded(
                      child: _ActionButton(
                        label: AppStrings.view,
                        icon: Icons.open_in_new_rounded,
                        color: widget.isDark
                            ? AppColors.primaryLight
                            : AppColors.primary,
                        outlined: true,
                        isDark: widget.isDark,
                        onTap: widget.onView,
                      ),
                    ),
                    if (widget.onAction != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ActionButton(
                          label: widget.actionLabel,
                          icon: Icons.check_circle_outline_rounded,
                          color: AppColors.success,
                          outlined: false,
                          isDark: widget.isDark,
                          onTap: widget.onAction!,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Mini Chip ─────────────────────────────────────────────────────────────

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.label,
    required this.color,
    required this.isDark,
    this.colored = false,
  });

  final String label;
  final Color color;
  final bool isDark;
  final bool colored;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: colored
              ? color.withOpacity(0.12)
              : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
          borderRadius: BorderRadius.circular(6),
          border: colored
              ? null
              : Border.all(color: AppColors.softBorder(isDark), width: 0.8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: colored
                ? color
                : (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondary),
          ),
        ),
      );
}

// ── Action Button ─────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.outlined,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool outlined;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            color: outlined ? Colors.transparent : color.withOpacity(0.14),
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            border: outlined
                ? Border.all(
                    color: color.withOpacity(0.40),
                    width: 1.5,
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      );
}

// ── Delete Confirmation Dialog ────────────────────────────────────────────

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.onConfirm});

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return AlertDialog(
      backgroundColor:
          isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusXl)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.10),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: const Icon(Icons.delete_outline_rounded,
                color: AppColors.error, size: 20),
          ),
          const SizedBox(width: 12),
          Text(AppStrings.deletePost,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
      content: Text(
        AppStrings.deletePostConfirm,
        style: theme.textTheme.bodyMedium?.copyWith(
          color:
              isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
          height: 1.5,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            AppStrings.cancel,
            style: TextStyle(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
          ),
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          child: const Text(AppStrings.delete,
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}