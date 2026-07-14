// lib/features/lost_items/presentation/screens/lost_item_detail_screen.dart
//
// UPDATED — full redesign with match banner, confirm-match flow,
// audit trail accordion, and LostItemStatus-aware action bar.
//
// Place at: lib/features/lost_items/presentation/screens/lost_item_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/user_role.dart';
import '../../domain/lost_item_model.dart';

class LostItemDetailScreen extends StatefulWidget {
  const LostItemDetailScreen({super.key, required this.item});
  final LostItem item;

  @override
  State<LostItemDetailScreen> createState() => _LostItemDetailScreenState();
}

class _LostItemDetailScreenState extends State<LostItemDetailScreen>
    with SingleTickerProviderStateMixin {
  late LostItem _item;
  bool _descExpanded = false;
  bool _auditExpanded = false;

  late final AnimationController _entryCtrl;
  late final Animation<double> _entryFade;
  late final Animation<Offset> _entrySlide;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _entryFade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _entrySlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  void _onConfirmMatch() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark
              ? AppColors.surfaceDark
              : AppColors.surfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusXl),
          ),
          title: const Text(
            'Confirm Match?',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: Text(
            'You\'re confirming that "${_item.matchedFoundItemTitle}" '
            'is indeed your item. This will start the claim process on '
            'the found item post.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMid(isDark),
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textMid(isDark)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _item = _item.copyWith(
                    matchConfirmedByOwner: true,
                    lostStatus: LostItemStatus.matched,
                  );
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      '✅ Match confirmed! Claim process started.',
                    ),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.all(16),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Yes, it\'s mine',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onNotMyItem() {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark
              ? AppColors.surfaceDark
              : AppColors.surfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusXl),
          ),
          title: const Text(
            'Not your item?',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: Text(
            'The match will be dismissed and we\'ll keep searching for '
            'your item.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMid(isDark),
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textMid(isDark)),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _item = _item.copyWith(
                    matchedFoundItemId: null,
                    matchedFoundItemTitle: null,
                    matchedAt: null,
                    matchConfirmedByOwner: false,
                    lostStatus: LostItemStatus.active,
                  );
                });
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text(
                'Dismiss match',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  void _onMarkResolved() {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark
              ? AppColors.surfaceDark
              : AppColors.surfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusXl),
          ),
          title: const Text(
            'Got your item back?',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: Text(
            'Mark this post as resolved. The finder will be notified '
            'and this post will be closed.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMid(isDark),
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Not yet',
                style: TextStyle(color: AppColors.textMid(isDark)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _item = _item.copyWith(
                    lostStatus: LostItemStatus.resolved,
                    resolvedAt: DateTime.now(),
                    matchConfirmedByOwner: true,
                  );
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('🎉 So happy you got it back!'),
                    backgroundColor: AppColors.resolvedColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    margin: const EdgeInsets.all(16),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.resolvedColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Yes, resolved!',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      body: FadeTransition(
        opacity: _entryFade,
        child: SlideTransition(
          position: _entrySlide,
          child: CustomScrollView(
            slivers: [
              _buildSliverAppBar(isDark),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      // Status chips row
                      _buildStatusRow(isDark),
                      const SizedBox(height: 16),

                      // Match banner
                      if (_item.isMatched)
                        _MatchBanner(
                          item: _item,
                          isDark: isDark,
                          onConfirm: _item.matchConfirmedByOwner
                              ? null
                              : _onConfirmMatch,
                          onDismiss: _item.matchConfirmedByOwner
                              ? null
                              : _onNotMyItem,
                        ),
                      if (_item.isMatched) const SizedBox(height: 16),

                      // Info grid
                      _buildInfoGrid(isDark),
                      const SizedBox(height: 16),

                      // Description
                      _buildDescriptionCard(isDark),
                      const SizedBox(height: 16),

                      // Reporter
                      _buildReporterCard(isDark),
                      const SizedBox(height: 16),

                      // Audit trail
                      _buildAuditTrail(isDark),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildActionBar(isDark),
    );
  }

  // ── Sliver App Bar ────────────────────────────────────────────────────────

  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      surfaceTintColor: Colors.transparent,
      leading: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withOpacity(0.4)
                : Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 16,
            color: AppColors.textHigh(isDark),
          ),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withOpacity(0.4)
                : Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: IconButton(
            icon: const Icon(Icons.share_rounded, size: 18),
            color: AppColors.textHigh(isDark),
            onPressed: () {},
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.lostColor.withOpacity(0.15),
                AppColors.warning.withOpacity(0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              // Icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: AppColors.lostGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.lostColor.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(_item.icon, color: Colors.white, size: 34),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  _item.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textHigh(isDark),
                    letterSpacing: -0.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  // ── Status row ────────────────────────────────────────────────────────────

  Widget _buildStatusRow(bool isDark) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // Category chip
        _Chip(
          label: _item.category,
          icon: _item.icon,
          bg: AppColors.lostColor.withOpacity(0.1),
          fg: AppColors.lostColor,
        ),
        // Status chip
        _Chip(
          label: _item.lostStatus.label,
          icon: _item.lostStatus.icon,
          bg: _item.lostStatus.color.withOpacity(0.12),
          fg: _item.lostStatus.color,
        ),
        // Reward chip
        if (_item.hasReward)
          _Chip(
            label: _item.reward!,
            icon: Icons.card_giftcard_rounded,
            bg: AppColors.success.withOpacity(0.12),
            fg: AppColors.success,
          ),
      ],
    );
  }

  // ── Info grid ─────────────────────────────────────────────────────────────

  Widget _buildInfoGrid(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.softBorder(isDark)),
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.location_on_rounded,
            label: 'Last seen at',
            value: _item.location,
            isDark: isDark,
            iconColor: AppColors.lostColor,
            divider: true,
          ),
          _InfoRow(
            icon: Icons.calendar_today_rounded,
            label: 'Date lost',
            value: _formatDate(_item.dateLost),
            isDark: isDark,
            iconColor: AppColors.primary,
            divider: _item.contactEmail != null,
          ),
          if (_item.contactEmail != null)
            _InfoRow(
              icon: Icons.email_rounded,
              label: 'Contact',
              value: _item.contactEmail!,
              isDark: isDark,
              iconColor: AppColors.teal,
              divider: false,
            ),
        ],
      ),
    );
  }

  // ── Description card ──────────────────────────────────────────────────────

  Widget _buildDescriptionCard(bool isDark) {
    final isLong = _item.description.length > 120;
    final displayText = (!_descExpanded && isLong)
        ? '${_item.description.substring(0, 120)}…'
        : _item.description;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.softBorder(isDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textLow(isDark),
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            displayText,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textHigh(isDark),
              height: 1.55,
            ),
          ),
          if (isLong) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => setState(() => _descExpanded = !_descExpanded),
              child: Text(
                _descExpanded ? 'Show less' : 'Read more',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Reporter card ─────────────────────────────────────────────────────────

  Widget _buildReporterCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.softBorder(isDark)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: AppColors.lostGradient),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              _item.reporterAvatar,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _item.reporterName,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textHigh(isDark),
                  ),
                ),
                Text(
                  '${_item.reporterRole.displayName} · Posted ${_item.timeAgo}',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textLow(isDark),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _item.reporterRole.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            ),
            child: Text(
              _item.reporterRole.badgeLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _item.reporterRole.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Audit Trail ───────────────────────────────────────────────────────────

  Widget _buildAuditTrail(bool isDark) {
    if (_item.auditTrail.isEmpty) return const SizedBox.shrink();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.softBorder(isDark)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _auditExpanded = !_auditExpanded),
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: AppColors.textMid(isDark),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Activity Log',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textHigh(isDark),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                    child: Text(
                      '${_item.auditTrail.length}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _auditExpanded ? 0.5 : 0,
                    duration: AppSizes.durationFast,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: AppColors.textMid(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_auditExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: _item.auditTrail.reversed
                    .toList()
                    .asMap()
                    .entries
                    .map((e) {
                      final isLast = e.key == _item.auditTrail.length - 1;
                      final entry = e.value;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: entry.action.color.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  entry.action.icon,
                                  size: 13,
                                  color: entry.action.color,
                                ),
                              ),
                              if (!isLast)
                                Container(
                                  width: 1.5,
                                  height: 28,
                                  color: AppColors.divider(isDark),
                                ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.action.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textHigh(isDark),
                                    ),
                                  ),
                                  if (entry.note != null)
                                    Text(
                                      entry.note!,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMid(isDark),
                                        height: 1.4,
                                      ),
                                    ),
                                  Text(
                                    entry.formattedDateTime,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textLow(isDark),
                                    ),
                                  ),
                                  SizedBox(height: isLast ? 0 : 12),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    })
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  // ── Action Bar ────────────────────────────────────────────────────────────

  Widget _buildActionBar(bool isDark) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        border: Border(top: BorderSide(color: AppColors.divider(isDark))),
      ),
      child: _buildActionButtons(isDark),
    );
  }

  Widget _buildActionButtons(bool isDark) {
    switch (_item.lostStatus) {
      case LostItemStatus.active:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: const Text('Edit Post'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textMid(isDark),
                  side: BorderSide(color: AppColors.softBorder(isDark)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: _onMarkResolved,
                icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                label: const Text('I found it!'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.resolvedColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        );

      case LostItemStatus.matched:
        if (_item.matchConfirmedByOwner) {
          return ElevatedButton.icon(
            onPressed: _onMarkResolved,
            icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
            label: const Text('Mark as Returned'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.resolvedColor,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          );
        }
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _onNotMyItem,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error.withOpacity(0.4)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Not mine',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _onConfirmMatch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                child: const Text('Yes, it\'s mine! 🎉'),
              ),
            ),
          ],
        );

      case LostItemStatus.resolved:
        return ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.share_rounded, size: 16),
          label: const Text('Share Success Story'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.resolvedColor,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        );
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Match Banner
// ─────────────────────────────────────────────────────────────────────────────

class _MatchBanner extends StatelessWidget {
  const _MatchBanner({
    required this.item,
    required this.isDark,
    this.onConfirm,
    this.onDismiss,
  });
  final LostItem item;
  final bool isDark;
  final VoidCallback? onConfirm;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final confirmed = item.matchConfirmedByOwner;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: confirmed
              ? [
                  AppColors.resolvedColor.withOpacity(0.12),
                  AppColors.teal.withOpacity(0.06),
                ]
              : [
                  AppColors.primary.withOpacity(0.12),
                  AppColors.info.withOpacity(0.06),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: (confirmed ? AppColors.resolvedColor : AppColors.primary)
              .withOpacity(0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                confirmed ? Icons.check_circle_rounded : Icons.link_rounded,
                size: 16,
                color: confirmed ? AppColors.resolvedColor : AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                confirmed ? 'Match Confirmed!' : 'Possible Match Found!',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: confirmed
                      ? AppColors.resolvedColor
                      : AppColors.primary,
                ),
              ),
              if (item.matchTimeAgo != null) ...[
                const Spacer(),
                Text(
                  item.matchTimeAgo!,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textLow(isDark),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '"${item.matchedFoundItemTitle}"',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textHigh(isDark),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            confirmed
                ? 'You confirmed this is your item. Claim process is active.'
                : 'A found item closely matches your description. '
                      'Please verify if it\'s yours.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMid(isDark),
              height: 1.4,
            ),
          ),
          if (!confirmed && (onConfirm != null || onDismiss != null)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (onDismiss != null)
                  OutlinedButton(
                    onPressed: onDismiss,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textMid(isDark),
                      side: BorderSide(color: AppColors.softBorder(isDark)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Text('Not mine'),
                  ),
                if (onDismiss != null) const SizedBox(width: 8),
                if (onConfirm != null)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusSm,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Yes, it\'s mine! →'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
  });
  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
    required this.iconColor,
    required this.divider,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool isDark;
  final Color iconColor;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textLow(isDark),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textHigh(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (divider)
          Divider(
            height: 1,
            indent: 58,
            endIndent: 16,
            color: AppColors.divider(isDark),
          ),
      ],
    );
  }
}
