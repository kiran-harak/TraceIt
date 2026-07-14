// lib/features/found_items/presentation/screens/audit_trail_screen.dart
//
// Full audit trail / chain-of-custody timeline screen.
// Works for BOTH lost and found items — just pass the list and metadata.
// Place at: lib/features/found_items/presentation/screens/audit_trail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/user_role.dart';
import '../../../../core/models/audit_log_entry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// AuditTrailScreen
// ─────────────────────────────────────────────────────────────────────────────

class AuditTrailScreen extends StatefulWidget {
  const AuditTrailScreen({
    super.key,
    required this.itemTitle,
    required this.itemType,
    required this.auditTrail,
    this.currentHolder,
    this.currentHolderRole,
  });

  /// Title of the lost/found item.
  final String itemTitle;

  /// 'lost' or 'found'.
  final String itemType;

  /// Ordered list of all audit log entries for this item.
  final List<AuditLogEntry> auditTrail;

  /// Name of whoever currently holds the item (null if original finder still has it).
  final String? currentHolder;
  final UserRole? currentHolderRole;

  @override
  State<AuditTrailScreen> createState() => _AuditTrailScreenState();
}

class _AuditTrailScreenState extends State<AuditTrailScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fade;

  bool get _isFound => widget.itemType == 'found';
  Color get _accentColor =>
      _isFound ? AppColors.foundColor : AppColors.lostColor;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: AppColors.textHigh(isDark),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Audit Trail',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              widget.itemTitle,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMid(isDark),
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _accentColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
              child: Text(
                '${widget.auditTrail.length} event${widget.auditTrail.length == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _accentColor,
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.divider(isDark)),
        ),
      ),
      body: widget.auditTrail.isEmpty
          ? _EmptyState(isDark: isDark, theme: theme)
          : FadeTransition(
              opacity: _fade,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Current custody banner
                  if (widget.currentHolder != null)
                    SliverToBoxAdapter(
                      child: _CustodyBanner(
                        holder: widget.currentHolder!,
                        holderRole: widget.currentHolderRole,
                        isDark: isDark,
                        theme: theme,
                      ),
                    ),

                  // Info row
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 13,
                            color: AppColors.textLow(isDark),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Events are immutable and timestamped in UTC',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textLow(isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Timeline entries
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final entry = widget.auditTrail[index];
                        final isLast = index == widget.auditTrail.length - 1;
                        return _TimelineEntry(
                          entry: entry,
                          isFirst: index == 0,
                          isLast: isLast,
                          isDark: isDark,
                          theme: theme,
                          index: index,
                        );
                      }, childCount: widget.auditTrail.length),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custody Banner
// ─────────────────────────────────────────────────────────────────────────────

class _CustodyBanner extends StatelessWidget {
  const _CustodyBanner({
    required this.holder,
    required this.holderRole,
    required this.isDark,
    required this.theme,
  });

  final String holder;
  final UserRole? holderRole;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final color = holderRole?.color ?? AppColors.primary;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.12 : 0.07),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              holderRole?.icon ?? Icons.person_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Currently With',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textLow(isDark),
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  holder,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHigh(isDark),
                  ),
                ),
                if (holderRole != null) ...[
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      holderRole!.badgeLabel,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: color,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(Icons.inventory_2_rounded, color: color, size: 20),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Timeline Entry
// ─────────────────────────────────────────────────────────────────────────────

class _TimelineEntry extends StatefulWidget {
  const _TimelineEntry({
    required this.entry,
    required this.isFirst,
    required this.isLast,
    required this.isDark,
    required this.theme,
    required this.index,
  });

  final AuditLogEntry entry;
  final bool isFirst;
  final bool isLast;
  final bool isDark;
  final ThemeData theme;
  final int index;

  @override
  State<_TimelineEntry> createState() => _TimelineEntryState();
}

class _TimelineEntryState extends State<_TimelineEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: 60 + widget.index * 60), () {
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
    final entry = widget.entry;
    final color = entry.action.color;
    final isCustody = entry.action.isCustodyTransfer;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Timeline column (dot + line)
              SizedBox(
                width: 36,
                child: Column(
                  children: [
                    // Dot
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color.withOpacity(widget.isDark ? 0.15 : 0.10),
                        shape: BoxShape.circle,
                        border: Border.all(color: color, width: 2),
                      ),
                      child: Icon(entry.action.icon, size: 14, color: color),
                    ),
                    // Connector line
                    if (!widget.isLast)
                      Expanded(
                        child: Center(
                          child: Container(
                            width: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  color.withOpacity(0.4),
                                  AppColors.softBorder(widget.isDark),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Content card
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: widget.isLast ? 0 : 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isCustody
                          ? color.withOpacity(widget.isDark ? 0.08 : 0.05)
                          : (widget.isDark
                                ? AppColors.surface2Dark
                                : AppColors.surface2Light),
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      border: Border.all(
                        color: isCustody
                            ? color.withOpacity(0.25)
                            : AppColors.softBorder(widget.isDark),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Action label + timestamp
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                entry.action.label,
                                style: widget.theme.textTheme.bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textHigh(widget.isDark),
                                    ),
                              ),
                            ),
                            Text(
                              entry.formattedDateTime,
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textLow(widget.isDark),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // Actor row
                        Row(
                          children: [
                            Icon(
                              entry.actorRole.icon,
                              size: 12,
                              color: entry.actorRole.color,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${entry.actorName} · ${entry.actorRole.displayName}',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textMid(widget.isDark),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        // Custody transfer arrow
                        if (entry.fromHolder != null &&
                            entry.toHolder != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(
                                widget.isDark ? 0.10 : 0.07,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  size: 12,
                                  color: color,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  entry.fromHolder!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 12,
                                    color: color,
                                  ),
                                ),
                                Text(
                                  entry.toHolder!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // Note
                        if (entry.note != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            entry.note!,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMid(widget.isDark),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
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

// ─────────────────────────────────────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isDark, required this.theme});
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.history_rounded,
                size: 32,
                color: AppColors.textLow(isDark),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Events Yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'The audit trail will appear here once actions\nare taken on this item.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textMid(isDark),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
