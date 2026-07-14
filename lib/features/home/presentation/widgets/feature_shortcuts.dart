import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';

// ─── Shortcut model ───────────────────────────────────────────────────────────

class _Shortcut {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _Shortcut({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

// ─── FeatureShortcuts widget ──────────────────────────────────────────────────

/// A 2-column grid of feature shortcut tiles shown on the Home screen.
/// Pass navigation callbacks through each [on*] parameter.
///
/// Usage:
/// ```dart
/// FeatureShortcuts(
///   onReportLost:      () => context.push(AppRoutePaths.createPost),
///   onReportFound:     () => context.push(AppRoutePaths.createPost),
///   onBrowseAll:       () => context.push(AppRoutePaths.search),
///   onCampusMap:       () => context.push(AppRoutePaths.campusMap),
///   onMyPosts:         () => context.push(AppRoutePaths.myPosts),
///   onNotifications:   () => context.push(AppRoutePaths.notifications),
/// )
/// ```
class FeatureShortcuts extends StatelessWidget {
  const FeatureShortcuts({
    super.key,
    required this.onReportLost,
    required this.onReportFound,
    required this.onBrowseAll,
    required this.onCampusMap,
    required this.onMyPosts,
    required this.onNotifications,
    this.notificationCount = 0,
  });

  final VoidCallback onReportLost;
  final VoidCallback onReportFound;
  final VoidCallback onBrowseAll;
  final VoidCallback onCampusMap;
  final VoidCallback onMyPosts;
  final VoidCallback onNotifications;

  /// Shows a red badge on the Notifications tile when > 0.
  final int notificationCount;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final shortcuts = [
      _Shortcut(
        icon: Icons.report_problem_rounded,
        label: AppStrings.reportLost,
        subtitle: AppStrings.reportLostSub,
        color: AppColors.lostColor,
        onTap: onReportLost,
      ),
      _Shortcut(
        icon: Icons.volunteer_activism_rounded,
        label: AppStrings.reportFound,
        subtitle: AppStrings.reportFoundSub,
        color: AppColors.foundColor,
        onTap: onReportFound,
      ),
      _Shortcut(
        icon: Icons.manage_search_rounded,
        label: AppStrings.browseAll,
        subtitle: AppStrings.browseAllSub,
        color: AppColors.primary,
        onTap: onBrowseAll,
      ),
      _Shortcut(
        icon: Icons.map_rounded,
        label: AppStrings.campusMap,
        subtitle: AppStrings.campusMapSub,
        color: AppColors.foundColor,
        onTap: onCampusMap,
      ),
      _Shortcut(
        icon: Icons.history_rounded,
        label: AppStrings.myPosts,
        subtitle: AppStrings.myPostsSub,
        color: AppColors.resolvedColor,
        onTap: onMyPosts,
      ),
      _Shortcut(
        icon: Icons.notifications_outlined,
        label: AppStrings.notifications,
        subtitle: AppStrings.notificationsSub,
        color: AppColors.info,
        onTap: onNotifications,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSizes.xl, 0, AppSizes.xl, 14),
          child: Text(
            AppStrings.quickActions,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: shortcuts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.1,
            ),
            itemBuilder: (context, i) => _ShortcutTile(
              shortcut: shortcuts[i],
              isDark: isDark,
              theme: theme,
              index: i,
              badge: shortcuts[i].label == AppStrings.notifications
                  ? notificationCount
                  : 0,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Individual shortcut tile ─────────────────────────────────────────────────

class _ShortcutTile extends StatefulWidget {
  const _ShortcutTile({
    required this.shortcut,
    required this.isDark,
    required this.theme,
    required this.index,
    this.badge = 0,
  });

  final _Shortcut shortcut;
  final bool isDark;
  final ThemeData theme;
  final int index;
  final int badge;

  @override
  State<_ShortcutTile> createState() => _ShortcutTileState();
}

class _ShortcutTileState extends State<_ShortcutTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.index * 55), () {
      if (mounted) _entryCtrl.forward();
    });
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s      = widget.shortcut;
    final isDark = widget.isDark;
    final theme  = widget.theme;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            HapticFeedback.selectionClick();
            s.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.95 : 1.0,
            duration: const Duration(milliseconds: 120),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDark
                    : AppColors.surfaceLight,
                borderRadius:
                    BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(
                  color: s.color.withOpacity(0.18),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withOpacity(isDark ? 0.14 : 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon box
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: s.color
                              .withOpacity(isDark ? 0.14 : 0.10),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(s.icon,
                            color: s.color, size: 17),
                      ),
                      // Badge dot
                      if (widget.badge > 0)
                        Positioned(
                          top: -4,
                          right: -4,
                          child: Container(
                            constraints: const BoxConstraints(
                                minWidth: 16, minHeight: 16),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusFull),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.surfaceDark
                                    : AppColors.surfaceLight,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              widget.badge > 9
                                  ? '9+'
                                  : '${widget.badge}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(width: 10),

                  // Label + subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          s.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimary,
                            fontSize: 11.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.subtitle,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiary,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Chevron
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 14,
                    color: s.color.withOpacity(0.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}