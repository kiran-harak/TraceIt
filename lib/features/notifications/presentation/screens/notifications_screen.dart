import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';

// ── Inline notification model ──────────────────────────────────────────────
enum _NotifType { match, response, reminder, claim, system }

class _Notif {
  const _Notif({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.isRead = false,
  });
  final String id;
  final _NotifType type;
  final String title;
  final String body;
  final DateTime time;
  final bool isRead;

  _Notif copyWith({bool? isRead}) => _Notif(
        id: id, type: type, title: title,
        body: body, time: time,
        isRead: isRead ?? this.isRead,
      );
}

// ── Demo data ──────────────────────────────────────────────────────────────
final List<_Notif> _demoNotifs = [
  _Notif(
    id: 'n1', type: _NotifType.match,
    title: 'Possible match found!',
    body: 'Someone reported finding a Black iPhone 14 near the Library.',
    time: DateTime.now().subtract(const Duration(minutes: 12)),
  ),
  _Notif(
    id: 'n2', type: _NotifType.response,
    title: 'New response on your post',
    body: 'Riya Thakur responded to your lost Blue Backpack report.',
    time: DateTime.now().subtract(const Duration(hours: 1)),
  ),
  _Notif(
    id: 'n3', type: _NotifType.claim,
    title: 'Item claimed',
    body: 'Your found item "Silver Chain Bracelet" has been marked as claimed.',
    time: DateTime.now().subtract(const Duration(hours: 3)),
    isRead: true,
  ),
  _Notif(
    id: 'n4', type: _NotifType.reminder,
    title: 'Reminder: Active post',
    body: 'Your lost item post "Engineering Drawing Box" is still active.',
    time: DateTime.now().subtract(const Duration(hours: 6)),
    isRead: true,
  ),
  _Notif(
    id: 'n5', type: _NotifType.match,
    title: 'Possible match found!',
    body: 'A found Algorithms Textbook was reported near the Canteen.',
    time: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    isRead: true,
  ),
  _Notif(
    id: 'n6', type: _NotifType.system,
    title: 'Welcome to TraceIt!',
    body: 'Start by reporting a lost or found item on campus.',
    time: DateTime.now().subtract(const Duration(days: 2)),
    isRead: true,
  ),
];

// ── Screen ─────────────────────────────────────────────────────────────────
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<_Notif> _notifs;

  @override
  void initState() {
    super.initState();
    _notifs = List.from(_demoNotifs);
  }

  int get _unreadCount => _notifs.where((n) => !n.isRead).length;

  void _markAllRead() {
    HapticFeedback.mediumImpact();
    setState(() {
      _notifs = _notifs.map((n) => n.copyWith(isRead: true)).toList();
    });
  }

  void _markRead(String id) {
    setState(() {
      _notifs = _notifs.map((n) => n.id == id ? n.copyWith(isRead: true) : n).toList();
    });
  }

  void _remove(String id) {
    final removed = _notifs.firstWhere((n) => n.id == id);
    setState(() => _notifs.removeWhere((n) => n.id == id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Notification removed'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () => setState(() => _notifs.insert(0, removed)),
        ),
      ),
    );
  }

  // Helpers
  static IconData _icon(_NotifType t) {
    switch (t) {
      case _NotifType.match:    return Icons.manage_search_rounded;
      case _NotifType.response: return Icons.chat_bubble_outline_rounded;
      case _NotifType.claim:    return Icons.handshake_outlined;
      case _NotifType.reminder: return Icons.access_time_rounded;
      case _NotifType.system:   return Icons.info_outline_rounded;
    }
  }

  static Color _color(_NotifType t) {
    switch (t) {
      case _NotifType.match:    return AppColors.foundColor;
      case _NotifType.response: return AppColors.primary;
      case _NotifType.claim:    return AppColors.resolvedColor;
      case _NotifType.reminder: return AppColors.lostColor;
      case _NotifType.system:   return AppColors.info;
    }
  }

  static String _label(_NotifType t) {
    switch (t) {
      case _NotifType.match:    return 'Match';
      case _NotifType.response: return 'Response';
      case _NotifType.claim:    return 'Claimed';
      case _NotifType.reminder: return 'Reminder';
      case _NotifType.system:   return 'System';
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24)   return '${diff.inHours}h ago';
    if (diff.inDays < 7)     return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  bool _isToday(DateTime dt) =>
      dt.day == DateTime.now().day &&
      dt.month == DateTime.now().month &&
      dt.year == DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final today   = _notifs.where((n) => _isToday(n.time)).toList();
    final earlier = _notifs.where((n) => !_isToday(n.time)).toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text(
              AppStrings.notifications,
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
            ),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
                child: Text(
                  '$_unreadCount',
                  style: const TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w800,
                      color: Colors.white),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text(
                AppStrings.markAllRead,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.primaryLight : AppColors.primary),
              ),
            ),
        ],
      ),
      body: _notifs.isEmpty
          ? _EmptyNotifs(isDark: isDark)
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(
                  top: AppSizes.sm, bottom: AppSizes.scrollBottomPadding),
              children: [
                if (today.isNotEmpty) ...[
                  _GroupLabel(label: 'Today', isDark: isDark),
                  ...today.map((n) => _NotifTile(
                        notif: n,
                        isDark: isDark,
                        icon: _icon(n.type),
                        color: _color(n.type),
                        label: _label(n.type),
                        timeAgo: _timeAgo(n.time),
                        onTap: () => _markRead(n.id),
                        onDismiss: () => _remove(n.id),
                      )),
                ],
                if (earlier.isNotEmpty) ...[
                  _GroupLabel(label: 'Earlier', isDark: isDark),
                  ...earlier.map((n) => _NotifTile(
                        notif: n,
                        isDark: isDark,
                        icon: _icon(n.type),
                        color: _color(n.type),
                        label: _label(n.type),
                        timeAgo: _timeAgo(n.time),
                        onTap: () => _markRead(n.id),
                        onDismiss: () => _remove(n.id),
                      )),
                ],
              ],
            ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.label, required this.isDark});
  final String label;
  final bool isDark;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
        child: Text(
          label,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiary),
        ),
      );
}

class _NotifTile extends StatefulWidget {
  const _NotifTile({
    required this.notif,
    required this.isDark,
    required this.icon,
    required this.color,
    required this.label,
    required this.timeAgo,
    required this.onTap,
    required this.onDismiss,
  });
  final _Notif notif;
  final bool isDark;
  final IconData icon;
  final Color color;
  final String label;
  final String timeAgo;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  State<_NotifTile> createState() => _NotifTileState();
}

class _NotifTileState extends State<_NotifTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(const Duration(milliseconds: 30), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !widget.notif.isRead;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Dismissible(
          key: Key(widget.notif.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: AppColors.error.withOpacity(0.12),
            child: Icon(Icons.delete_outline_rounded,
                color: AppColors.error, size: 22),
          ),
          onDismissed: (_) => widget.onDismiss(),
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              margin: const EdgeInsets.symmetric(
                  horizontal: AppSizes.xl, vertical: AppSizes.xs + 2),
              padding: const EdgeInsets.all(AppSizes.md + 2),
              decoration: BoxDecoration(
                color: isUnread
                    ? widget.color.withOpacity(widget.isDark ? 0.06 : 0.04)
                    : (widget.isDark
                        ? AppColors.surfaceDark
                        : AppColors.surfaceLight),
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(
                  color: isUnread
                      ? widget.color.withOpacity(0.20)
                      : (widget.isDark
                          ? AppColors.borderDark.withOpacity(0.5)
                          : AppColors.borderLight.withOpacity(0.7)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(widget.isDark ? 0.10 : 0.03),
                    blurRadius: 6, offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon box
                  Container(
                    width: AppSizes.iconBoxMd, height: AppSizes.iconBoxMd,
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    child: Icon(widget.icon, color: widget.color,
                        size: AppSizes.iconMd),
                  ),
                  const SizedBox(width: AppSizes.md),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Type badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: widget.color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(
                                    AppSizes.radiusFull),
                              ),
                              child: Text(
                                widget.label,
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                    color: widget.color),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              widget.timeAgo,
                              style: TextStyle(
                                  fontSize: 10,
                                  color: widget.isDark
                                      ? AppColors.textTertiaryDark
                                      : AppColors.textTertiary),
                            ),
                            if (isUnread) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 7, height: 7,
                                decoration: BoxDecoration(
                                  color: widget.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.notif.title,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: widget.isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimary),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.notif.body,
                          style: TextStyle(
                              fontSize: 12,
                              height: 1.45,
                              color: widget.isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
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

class _EmptyNotifs extends StatelessWidget {
  const _EmptyNotifs({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.xl5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.iconBoxXl, height: AppSizes.iconBoxXl,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(AppSizes.radiusXl2),
                ),
                child: Icon(Icons.notifications_none_rounded,
                    size: AppSizes.iconXl3 - 8,
                    color: AppColors.primary.withOpacity(0.4)),
              ),
              const SizedBox(height: AppSizes.lg),
              Text(
                AppStrings.noNotifications,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimary),
              ),
              const SizedBox(height: AppSizes.sm),
              Text(
                AppStrings.noNotificationsSub,
                style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}