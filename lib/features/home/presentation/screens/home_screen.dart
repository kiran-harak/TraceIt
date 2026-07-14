
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../lost_items/domain/lost_item_model.dart';
import '../../../found_items/domain/found_item_model.dart';
import '../../../lost_items/presentation/screens/lost_item_detail_screen.dart';
import '../../../found_items/presentation/screens/found_item_detail_screen.dart';
import '../../../posts/presentation/screens/create_post_screen.dart';
import '../../../posts/presentation/screens/my_posts_screen.dart';
import '../../../search/presentation/screens/search_screen.dart';
import '../widgets/home_header.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/user_session.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _totalLost = 0;
  int _totalFound = 0;
  int _totalResolved = 0;

  List<LostItem> _recentLost = [];
  List<FoundItem> _recentFound = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final lostRes = await Supabase.instance.client
          .from('lost_items')
          .select()
          .order('created_at', ascending: false)
          .limit(6);

      final foundRes = await Supabase.instance.client
          .from('found_items')
          .select()
          .order('created_at', ascending: false)
          .limit(6);

      final lostCount = await Supabase.instance.client
          .from('lost_items')
          .count(CountOption.exact);

      final foundCount = await Supabase.instance.client
          .from('found_items')
          .count(CountOption.exact);

      final resolvedLostCount = await Supabase.instance.client
          .from('lost_items')
          .count(CountOption.exact)
          .eq('lost_status', 'resolved');

      final resolvedFoundCount = await Supabase.instance.client
          .from('found_items')
          .count(CountOption.exact)
          .eq('claim_status', 'handed_over');

      if (mounted) {
        setState(() {
          _recentLost = lostRes.map((j) => LostItem.fromJson(j)).toList();
          _recentFound = foundRes.map((j) => FoundItem.fromJson(j)).toList();
          _totalLost = lostCount;
          _totalFound = foundCount;
          _totalResolved = resolvedLostCount + resolvedFoundCount;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading home stats: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _push(Widget screen) => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => screen,
          transitionsBuilder: (_, anim, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );

  void _pushUp(Widget screen) => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => screen,
          transitionsBuilder: (_, anim, __, child) => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 380),
        ),
      );

  void _goSearch() {
    HapticFeedback.selectionClick();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const SearchScreen(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 220),
      ),
    );
  }

  void _reportLost()  => _pushUp(const CreatePostScreen(initialType: 'lost'));
  void _reportFound() => _pushUp(const CreatePostScreen(initialType: 'found'));
  void _goMyPosts()   => _push(const MyPostsScreen());

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final userName = UserSession.instance.name.isNotEmpty
        ? UserSession.instance.name.split(' ').first
        : 'SPITian';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadStats,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── Header ────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: HomeHeader(
                userName: userName,
                unreadCount: 0,
                onSearchTap: _goSearch,
              ),
            ),

            // ── Stats row ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: _isLoading
                    ? _StatsShimmer(isDark: isDark)
                    : Row(
                        children: [
                          Expanded(child: _StatCard(
                            label: 'Lost',
                            count: _totalLost,
                            icon: Icons.manage_search_rounded,
                            color: AppColors.lostColor,
                            isDark: isDark,
                          )),
                          const SizedBox(width: 10),
                          Expanded(child: _StatCard(
                            label: 'Found',
                            count: _totalFound,
                            icon: Icons.check_circle_rounded,
                            color: AppColors.foundColor,
                            isDark: isDark,
                          )),
                          const SizedBox(width: 10),
                          Expanded(child: _StatCard(
                            label: 'Resolved',
                            count: _totalResolved,
                            icon: Icons.verified_rounded,
                            color: AppColors.resolvedColor,
                            isDark: isDark,
                          )),
                        ],
                      ).animate().fade(duration: 500.ms).slideY(
                            begin: 0.1, curve: Curves.easeOutCubic),
              ),
            ),

            // ── Quick Actions ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _ActionTile(
                          icon: Icons.report_problem_rounded,
                          label: 'Report Lost',
                          color: AppColors.lostColor,
                          isDark: isDark,
                          onTap: _reportLost,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _ActionTile(
                          icon: Icons.volunteer_activism_rounded,
                          label: 'Report Found',
                          color: AppColors.foundColor,
                          isDark: isDark,
                          onTap: _reportFound,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _ActionTile(
                          icon: Icons.search_rounded,
                          label: 'Search',
                          color: AppColors.primary,
                          isDark: isDark,
                          onTap: _goSearch,
                        )),
                        const SizedBox(width: 10),
                        Expanded(child: _ActionTile(
                          icon: Icons.history_rounded,
                          label: 'My Posts',
                          color: AppColors.teal,
                          isDark: isDark,
                          onTap: _goMyPosts,
                        )),
                      ],
                    ),
                  ],
                ).animate().fade(duration: 450.ms, delay: 80.ms).slideY(begin: 0.08),
              ),
            ),

            // ── Recently Lost ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: AppStrings.recentlyLost,
                accentColor: AppColors.lostColor,
                onSeeAll: () => _snack(AppStrings.comingSoon),
              ).animate().fade(duration: 400.ms, delay: 150.ms),
            ),
            if (_isLoading)
              const SliverToBoxAdapter(
                child: SizedBox(height: 162, child: _HorizontalShimmer()),
              )
            else if (_recentLost.isEmpty)
              SliverToBoxAdapter(
                child: _EmptyState(
                  message: 'No lost items reported yet.',
                  icon: Icons.search_off_rounded,
                  isDark: isDark,
                ),
              )
            else
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 162,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _recentLost.length,
                    itemBuilder: (_, i) => _LostMiniCard(
                      item: _recentLost[i],
                      onTap: () => _push(LostItemDetailScreen(item: _recentLost[i])),
                    ).animate().fade(delay: (i * 60).ms).slideX(begin: 0.05),
                  ),
                ),
              ),

            // ── Recently Found ────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: AppStrings.recentlyFound,
                accentColor: AppColors.foundColor,
                onSeeAll: () => _snack(AppStrings.comingSoon),
              ).animate().fade(duration: 400.ms, delay: 200.ms),
            ),
            if (_isLoading)
              const SliverToBoxAdapter(
                child: SizedBox(height: 162, child: _HorizontalShimmer()),
              )
            else if (_recentFound.isEmpty)
              SliverToBoxAdapter(
                child: _EmptyState(
                  message: 'No found items reported yet.',
                  icon: Icons.inbox_rounded,
                  isDark: isDark,
                ),
              )
            else
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 162,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _recentFound.length,
                    itemBuilder: (_, i) => _FoundMiniCard(
                      item: _recentFound[i],
                      onTap: () => _push(FoundItemDetailScreen(item: _recentFound[i])),
                    ).animate().fade(delay: (i * 60).ms).slideX(begin: 0.05),
                  ),
                ),
              ),

            // ── Campus Zones ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Campus Zones',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _campusZones.map((zone) {
                        return _ZoneChip(
                          label: zone,
                          isDark: isDark,
                          onTap: () => _snack(AppStrings.comingSoon),
                        );
                      }).toList(),
                    ),
                  ],
                ).animate().fade(duration: 400.ms, delay: 250.ms),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 110)),
          ],
        ),
      ),
    );
  }
}

// ── Campus Zones ─────────────────────────────────────────────────────────────
const _campusZones = [
  'Library', 'Canteen', 'SPJIMR Mess', 'Hostel', 'Parking Lot',
  'Classroom Block', 'Lake Area', 'Admin Block', 'Sports Ground',
  'Workshop', 'Seminar Hall', 'Main Gate',
];

// ── Zone Chip ────────────────────────────────────────────────────────────────
class _ZoneChip extends StatelessWidget {
  const _ZoneChip({required this.label, required this.isDark, required this.onTap});
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); onTap(); },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.softBorder(isDark), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on_rounded, size: 11,
                color: isDark ? AppColors.primaryLight : AppColors.primary),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section Header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.accentColor,
    required this.onSeeAll,
  });
  final String title;
  final Color accentColor;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700, letterSpacing: -0.3),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              'See all',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat Card ────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final String   label;
  final int      count;
  final IconData icon;
  final Color    color;
  final bool     isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.softBorder(isDark), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats Shimmer ────────────────────────────────────────────────────────────
class _StatsShimmer extends StatelessWidget {
  const _StatsShimmer({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (i) => Expanded(
        child: Container(
          margin: EdgeInsets.only(left: i > 0 ? 10 : 0),
          height: 90,
          decoration: BoxDecoration(
            color: AppColors.shimmerBase(isDark),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      )),
    );
  }
}

// ── Horizontal Shimmer ───────────────────────────────────────────────────────
class _HorizontalShimmer extends StatelessWidget {
  const _HorizontalShimmer();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: 4,
      itemBuilder: (_, i) => Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppColors.shimmerBase(isDark),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, required this.icon, required this.isDark});
  final String message;
  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 80,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.softBorder(isDark)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textLow(isDark), size: 22),
            const SizedBox(height: 6),
            Text(
              message,
              style: TextStyle(fontSize: 12, color: AppColors.textMid(isDark)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Action Tile ───────────────────────────────────────────────────────────────
class _ActionTile extends StatefulWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });
  final IconData icon;
  final String   label;
  final Color    color;
  final bool     isDark;
  final VoidCallback onTap;

  @override
  State<_ActionTile> createState() => _ActionTileState();
}

class _ActionTileState extends State<_ActionTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 100));
    _scale = Tween<double>(begin: 1.0, end: 0.93)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp:   (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: widget.isDark ? 0.12 : 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.color.withValues(alpha: 0.20), width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: widget.color, size: 22),
              const SizedBox(height: 6),
              Text(
                widget.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: widget.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 9.5,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Lost Mini Card ────────────────────────────────────────────────────────────
class _LostMiniCard extends StatelessWidget {
  const _LostMiniCard({required this.item, required this.onTap});
  final LostItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppColors.lostColor.withValues(alpha: 0.15), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.lostColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, color: AppColors.lostColor, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                Icon(Icons.location_on_rounded, size: 9,
                    color: AppColors.textLow(isDark)),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    item.location,
                    style: TextStyle(fontSize: 9, color: AppColors.textLow(isDark)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Found Mini Card ───────────────────────────────────────────────────────────
class _FoundMiniCard extends StatelessWidget {
  const _FoundMiniCard({required this.item, required this.onTap});
  final FoundItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppColors.foundColor.withValues(alpha: 0.15), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.foundColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, color: AppColors.foundColor, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              item.title,
              style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700, fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                Icon(Icons.location_on_rounded, size: 9,
                    color: AppColors.textLow(isDark)),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    item.location,
                    style: TextStyle(fontSize: 9, color: AppColors.textLow(isDark)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}