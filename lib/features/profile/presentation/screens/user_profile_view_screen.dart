
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../lost_items/data/dummy_lost_items.dart';
import '../../../lost_items/domain/lost_item_model.dart';
import '../../../found_items/data/dummy_found_items.dart';
import '../../../found_items/domain/found_item_model.dart';

// ─── Args ─────────────────────────────────────────────────────────────────────

class UserProfileArgs {
  const UserProfileArgs({
    required this.name,
    required this.initials,
    required this.email,
    required this.department,
    required this.role,
    required this.gradientColors,
    this.joinedYear = '2023',
  });

  final String name;
  final String initials;
  final String email;
  final String department;
  final String role;
  final List<Color> gradientColors;
  final String joinedYear;
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class UserProfileViewScreen extends StatefulWidget {
  const UserProfileViewScreen({super.key, required this.args});
  final UserProfileArgs args;

  @override
  State<UserProfileViewScreen> createState() => _UserProfileViewScreenState();
}

class _UserProfileViewScreenState extends State<UserProfileViewScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  // Filter posts by reporter name (demo)
  late final List<LostItem> _lostPosts;
  late final List<FoundItem> _foundPosts;

  @override
  void initState() {
    super.initState();

    _tabCtrl = TabController(length: 2, vsync: this);

    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));

    // In Phase 2 these come from Firestore .where('reporterName', '==', name)
    _lostPosts = DummyLostItems.all
        .where((i) => i.reporterName == widget.args.name)
        .toList();
    _foundPosts = DummyFoundItems.all
        .where((i) => i.reporterName == widget.args.name)
        .toList();

    // If no match found for demo, show all (so screen is never empty)
    if (_lostPosts.isEmpty && _foundPosts.isEmpty) {
      _lostPosts.addAll(DummyLostItems.all.take(2));
      _foundPosts.addAll(DummyFoundItems.all.take(2));
    }

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  int get _totalPosts => _lostPosts.length + _foundPosts.length;

  int get _resolvedPosts =>
      _lostPosts.where((i) => i.isResolved).length +
      _foundPosts.where((i) => i.isClaimed).length;

  void _contactUser() {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Message ${widget.args.name} — coming in Phase 2!',
          style: const TextStyle(fontWeight: FontWeight.w700)),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.primary,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      duration: const Duration(seconds: 2),
    ));
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: NestedScrollView(
        physics: const BouncingScrollPhysics(),
        headerSliverBuilder: (_, __) => [
          // ── Gradient header ──────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor:
                isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _ProfileHeader(args: widget.args),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                color:
                    isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                child: TabBar(
                  controller: _tabCtrl,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 2.5,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary,
                  labelStyle: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500),
                  tabs: [
                    Tab(
                        child: _TabLabel(
                            label: 'Lost Posts',
                            count: _lostPosts.length)),
                    Tab(
                        child: _TabLabel(
                            label: 'Found Posts',
                            count: _foundPosts.length)),
                  ],
                ),
              ),
            ),
          ),

          // ── Stats row ────────────────────────────────────
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: _StatsRow(
                  totalPosts: _totalPosts,
                  resolved: _resolvedPosts,
                  joinedYear: widget.args.joinedYear,
                  accentColor: widget.args.gradientColors.last,
                  isDark: isDark,
                ),
              ),
            ),
          ),

          // ── Contact button ────────────────────────────────
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: AppSizes.buttonMd,
                        child: ElevatedButton.icon(
                          onPressed: _contactUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    AppSizes.radiusMd)),
                            textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14),
                          ),
                          icon: const Icon(Icons.mail_outline_rounded,
                              size: 17),
                          label: const Text('Contact'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: AppSizes.buttonMd,
                      child: OutlinedButton(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Report Abuse — Phase 2',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700)),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppColors.error,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12)),
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: BorderSide(
                              color: AppColors.error.withOpacity(0.5)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  AppSizes.radiusMd)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14),
                        ),
                        child: const Icon(Icons.flag_outlined, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],

        // ── Tab content ────────────────────────────────────
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _PostList<LostItem>(
              items: _lostPosts,
              isLost: true,
              isDark: isDark,
              theme: theme,
            ),
            _PostList<FoundItem>(
              items: _foundPosts,
              isLost: false,
              isDark: isDark,
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Profile Header ───────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.args});
  final UserProfileArgs args;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: args.gradientColors,
        ),
      ),
      child: Stack(
        children: [
          // Decorative orb
          Positioned(
            top: -50,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 52, 22, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Avatar
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.35),
                          Colors.white.withOpacity(0.15),
                        ],
                      ),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 2.5),
                    ),
                    child: Center(
                      child: Text(
                        args.initials.length >= 2
                            ? args.initials.substring(0, 2).toUpperCase()
                            : args.initials.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Name
                  Text(
                    args.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    args.email,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.72),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Role + Dept badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Badge(label: args.role, icon: Icons.school_rounded),
                      const SizedBox(width: 8),
                      _Badge(
                          label: args.department,
                          icon: Icons.computer_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stats Row ────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.totalPosts,
    required this.resolved,
    required this.joinedYear,
    required this.accentColor,
    required this.isDark,
  });

  final int totalPosts;
  final int resolved;
  final String joinedYear;
  final Color accentColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: isDark
                ? AppColors.borderDark.withOpacity(0.5)
                : AppColors.borderLight.withOpacity(0.7),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.12 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            _StatTile(
              value: '$totalPosts',
              label: 'Posts',
              color: accentColor,
            ),
            _VertDivider(isDark: isDark),
            _StatTile(
              value: '$resolved',
              label: 'Resolved',
              color: AppColors.resolvedColor,
            ),
            _VertDivider(isDark: isDark),
            _StatTile(
              value: joinedYear,
              label: 'Joined',
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _VertDivider extends StatelessWidget {
  const _VertDivider({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 36,
        color: isDark
            ? AppColors.dividerDark
            : AppColors.dividerLight,
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.50),
              letterSpacing: 0.3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tab label with count ─────────────────────────────────────────────────────

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.label, required this.count});
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label),
        if (count > 0) ...[
          const SizedBox(width: 6),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius:
                  BorderRadius.circular(AppSizes.radiusFull),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Post list ────────────────────────────────────────────────────────────────

class _PostList<T> extends StatelessWidget {
  const _PostList({
    required this.items,
    required this.isLost,
    required this.isDark,
    required this.theme,
  });

  final List<T> items;
  final bool isLost;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: (isLost ? AppColors.lostColor : AppColors.foundColor)
                    .withOpacity(0.10),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                isLost
                    ? Icons.manage_search_rounded
                    : Icons.check_circle_outline_rounded,
                size: 30,
                color: isLost ? AppColors.lostColor : AppColors.foundColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isLost ? 'No lost posts' : 'No found posts',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Posts will appear here.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.45)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
          20, 8, 20, AppSizes.scrollBottomPadding),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final delay = Duration(milliseconds: 60 * i);
        return _AnimatedPostCard(
          delay: delay,
          item: items[i],
          isLost: isLost,
          isDark: isDark,
          theme: theme,
        );
      },
    );
  }
}

// ─── Animated post card ───────────────────────────────────────────────────────

class _AnimatedPostCard extends StatefulWidget {
  const _AnimatedPostCard({
    required this.delay,
    required this.item,
    required this.isLost,
    required this.isDark,
    required this.theme,
  });

  final Duration delay;
  final dynamic item;
  final bool isLost;
  final bool isDark;
  final ThemeData theme;

  @override
  State<_AnimatedPostCard> createState() => _AnimatedPostCardState();
}

class _AnimatedPostCardState extends State<_AnimatedPostCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final color =
        widget.isLost ? AppColors.lostColor : AppColors.foundColor;
    final title = item.title as String;
    final category = item.category as String;
    final location = item.location as String;
    final timeAgo = item.timeAgo as String;
    final icon = item.icon as IconData;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.isDark
                ? AppColors.surfaceDark
                : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(
              color: widget.isDark
                  ? AppColors.borderDark.withOpacity(0.45)
                  : AppColors.borderLight.withOpacity(0.65),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black
                    .withOpacity(widget.isDark ? 0.10 : 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon box
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: widget.theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded,
                            size: 11, color: color.withOpacity(0.7)),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            location,
                            style: widget.theme.textTheme.bodySmall
                                ?.copyWith(
                              color: widget.theme.colorScheme.onSurface
                                  .withOpacity(0.50),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.access_time_rounded,
                            size: 11,
                            color: widget.theme.colorScheme.onSurface
                                .withOpacity(0.35)),
                        const SizedBox(width: 2),
                        Text(
                          timeAgo,
                          style: widget.theme.textTheme.bodySmall
                              ?.copyWith(
                            fontSize: 11,
                            color: widget.theme.colorScheme.onSurface
                                .withOpacity(0.40),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Category chip
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}