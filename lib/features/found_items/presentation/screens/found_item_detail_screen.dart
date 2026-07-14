// lib/features/found_items/presentation/screens/found_item_detail_screen.dart
//
// UPDATED — complete redesign with:
//  • Claim bottom sheet with verification question flow
//  • Authority banner (submitted / accepted states)
//  • ClaimStatus-aware action bar (4 states)
//  • Collapsible audit trail
//  • Chat navigation (once verified)
//
// Place at: lib/features/found_items/presentation/screens/found_item_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/user_role.dart';
import '../../../../core/models/audit_log_entry.dart';
import '../../domain/found_item_model.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../../core/services/user_session.dart';
import '../../../claims/presentation/widgets/qr_claim_card.dart';

class FoundItemDetailScreen extends StatefulWidget {
  const FoundItemDetailScreen({super.key, required this.item});
  final FoundItem item;

  @override
  State<FoundItemDetailScreen> createState() => _FoundItemDetailScreenState();
}

class _FoundItemDetailScreenState extends State<FoundItemDetailScreen>
    with SingleTickerProviderStateMixin {
  late FoundItem _item;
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
      duration: const Duration(milliseconds: 460),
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

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  // ── Claim flow ────────────────────────────────────────────────────────────

  void _openClaimSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _ClaimBottomSheet(item: _item, onClaim: _onClaimSubmitted),
    );
  }

  void _onClaimSubmitted(String claimerName, String claimerEmail) {
    setState(() {
      _item = _item.copyWith(
        claimStatus: ClaimStatus.pendingVerification,
        claimantName: claimerName,
        auditTrail: [
          ..._item.auditTrail,
          AuditLogEntry(
            id: 'al_${DateTime.now().millisecondsSinceEpoch}',
            timestamp: DateTime.now(),
            action: AuditAction.claimAttempted,
            actorId: 'current_user',
            actorName: claimerName,
            actorRole: UserRole.student,
            note:
                'Claim submitted${_item.hasVerificationQuestion ? ' with verification answer' : ''}',
          ),
        ],
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Claim submitted! You\'ll be notified once verified.',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _onConfirmHandover() {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark
            ? AppColors.surfaceDark
            : AppColors.surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusXl),
        ),
        title: const Text(
          'Confirm Handover',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: Text(
          'Confirm that you\'ve physically returned this item to '
          '${_item.claimantDisplayName}. This will close the post.',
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
                  claimStatus: ClaimStatus.handedOver,
                  handoverConfirmedAt: DateTime.now(),
                  auditTrail: [
                    ..._item.auditTrail,
                    AuditLogEntry(
                      id: 'al_ho_${DateTime.now().millisecondsSinceEpoch}',
                      timestamp: DateTime.now(),
                      action: AuditAction.handoverConfirmed,
                      actorId: _item.reporterId ?? 'finder',
                      actorName: _item.reporterName,
                      actorRole: _item.reporterRole,
                      note:
                          'Item physically returned to ${_item.claimantDisplayName}',
                    ),
                  ],
                );
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    '🎉 Handover confirmed! Great job returning the item.',
                  ),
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
              'Confirm',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _openChat() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) =>
            ChatScreen(item: _item, isFinderView: false),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                ),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      body: FadeTransition(
        opacity: _entryFade,
        child: SlideTransition(
          position: _entrySlide,
          child: CustomScrollView(
            slivers: [
              _buildSliverAppBar(),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildStatusRow(),
                      const SizedBox(height: 16),

                      // Authority banner
                      if (_item.submitToAuthority)
                        _AuthorityBanner(item: _item, isDark: isDark),
                      if (_item.submitToAuthority) const SizedBox(height: 16),

                      // Claim status banner
                      if (_item.claimStatus != ClaimStatus.unclaimed)
                        _ClaimStatusBanner(item: _item, isDark: isDark),
                      if (_item.claimStatus != ClaimStatus.unclaimed)
                        const SizedBox(height: 16),

                      // Verification hint
                      if (_item.hasVerificationQuestion &&
                          _item.claimStatus == ClaimStatus.unclaimed)
                        _VerificationHint(isDark: isDark),
                      if (_item.hasVerificationQuestion &&
                          _item.claimStatus == ClaimStatus.unclaimed)
                        const SizedBox(height: 16),

                      _buildInfoGrid(),
                      const SizedBox(height: 16),
                      _buildDescriptionCard(),
                      const SizedBox(height: 16),
                      _buildReporterCard(),
                      const SizedBox(height: 16),
                      if (_item.claimStatus == ClaimStatus.verified &&
                          _item.claimantId == UserSession.instance.id) ...[
                        const SizedBox(height: 16),
                        QrClaimCard(
                          itemId: _item.id,
                          claimantName: _item.claimantName ?? 'Claimant',
                          itemName: _item.title,
                        ),
                        const SizedBox(height: 24),
                      ],
                      _buildAuditTrail(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildActionBar(),
    );
  }

  // ── Sliver App Bar ────────────────────────────────────────────────────────

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 230,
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
                AppColors.foundColor.withOpacity(0.13),
                AppColors.teal.withOpacity(0.07),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 56),
              // Status ring around icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _item.claimStatus.color.withOpacity(0.12),
                ),
                child: Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _iconGradient(),
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _iconGradient().first.withOpacity(0.4),
                          blurRadius: 18,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Icon(_item.icon, color: Colors.white, size: 32),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  _item.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textHigh(isDark),
                    letterSpacing: -0.4,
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

  List<Color> _iconGradient() {
    switch (_item.claimStatus) {
      case ClaimStatus.unclaimed:
        return AppColors.foundGradient;
      case ClaimStatus.pendingVerification:
        return [AppColors.warning, const Color(0xFFEA580C)];
      case ClaimStatus.verified:
        return [AppColors.primary, AppColors.info];
      case ClaimStatus.handedOver:
        return [AppColors.resolvedColor, AppColors.teal];
    }
  }

  // ── Status row ────────────────────────────────────────────────────────────

  Widget _buildStatusRow() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(
          label: _item.category,
          icon: _item.icon,
          bg: AppColors.foundColor.withOpacity(0.1),
          fg: AppColors.foundColor,
        ),
        _Chip(
          label: _item.claimStatus.label,
          icon: _item.claimStatus.icon,
          bg: _item.claimStatus.color.withOpacity(0.12),
          fg: _item.claimStatus.color,
        ),
        if (_item.submitToAuthority)
          _Chip(
            label: _item.isWithAuthority
                ? 'With ${_item.targetAuthorityName ?? 'Authority'}'
                : 'Submitted to Authority',
            icon: Icons.account_balance_rounded,
            bg: AppColors.teal.withOpacity(0.1),
            fg: AppColors.teal,
          ),
      ],
    );
  }

  // ── Info grid ─────────────────────────────────────────────────────────────

  Widget _buildInfoGrid() {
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
            label: 'Found at',
            value: _item.location,
            isDark: isDark,
            iconColor: AppColors.foundColor,
            divider: true,
          ),
          _InfoRow(
            icon: Icons.calendar_today_rounded,
            label: 'Found on',
            value: _formatDate(_item.date),
            isDark: isDark,
            iconColor: AppColors.primary,
            divider:
                _item.handoverLocation != null || _item.contactEmail != null,
          ),
          if (_item.handoverLocation != null)
            _InfoRow(
              icon: Icons.storefront_rounded,
              label: 'Pick up at',
              value: _item.handoverLocation!,
              isDark: isDark,
              iconColor: AppColors.teal,
              divider: _item.contactEmail != null,
            ),
          if (_item.contactEmail != null)
            _InfoRow(
              icon: Icons.email_rounded,
              label: 'Contact',
              value: _item.contactEmail!,
              isDark: isDark,
              iconColor: AppColors.info,
              divider: false,
            ),
        ],
      ),
    );
  }

  // ── Description ───────────────────────────────────────────────────────────

  Widget _buildDescriptionCard() {
    final isLong = _item.description.length > 120;
    final text = (!_descExpanded && isLong)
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
            text,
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
                style: const TextStyle(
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

  Widget _buildReporterCard() {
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
              gradient: LinearGradient(colors: AppColors.foundGradient),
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

  // ── Audit trail ───────────────────────────────────────────────────────────

  Widget _buildAuditTrail() {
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
                      color: AppColors.foundColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                    ),
                    child: Text(
                      '${_item.auditTrail.length}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.foundColor,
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
                                  Row(
                                    children: [
                                      Text(
                                        entry.formattedDateTime,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.textLow(isDark),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: entry.actorRole.color
                                              .withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            AppSizes.radiusFull,
                                          ),
                                        ),
                                        child: Text(
                                          entry.actorRole.badgeLabel,
                                          style: TextStyle(
                                            fontSize: 8,
                                            fontWeight: FontWeight.w700,
                                            color: entry.actorRole.color,
                                          ),
                                        ),
                                      ),
                                    ],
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

  Widget _buildActionBar() {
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
      child: _buildActionButtons(),
    );
  }

  Widget _buildActionButtons() {
    switch (_item.claimStatus) {
      case ClaimStatus.unclaimed:
        return Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.surface2(isDark),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.softBorder(isDark)),
              ),
              child: IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.share_rounded,
                  size: 20,
                  color: AppColors.textMid(isDark),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _openClaimSheet,
                icon: const Icon(Icons.front_hand_rounded, size: 16),
                label: const Text('Claim This Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.foundColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        );

      case ClaimStatus.pendingVerification:
        return Container(
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.warning.withOpacity(0.12),
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            border: Border.all(color: AppColors.warning.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.warning),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Claim submitted — awaiting verification',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        );

      case ClaimStatus.verified:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _onConfirmHandover,
                icon: const Icon(Icons.check_rounded, size: 16),
                label: const Text('Confirm Handover'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.resolvedColor,
                  side: BorderSide(
                    color: AppColors.resolvedColor.withOpacity(0.5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: _openChat,
                icon: const Icon(Icons.chat_bubble_rounded, size: 16),
                label: const Text('Open Chat'),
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
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        );

      case ClaimStatus.handedOver:
        return Container(
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.resolvedColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            border: Border.all(color: AppColors.resolvedColor.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: AppColors.resolvedColor,
              ),
              const SizedBox(width: 10),
              Text(
                'Item returned to owner 🎉',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.resolvedColor,
                ),
              ),
            ],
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
// Authority Banner
// ─────────────────────────────────────────────────────────────────────────────

class _AuthorityBanner extends StatelessWidget {
  const _AuthorityBanner({required this.item, required this.isDark});
  final FoundItem item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final accepted = item.isWithAuthority;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.teal.withOpacity(0.12),
            AppColors.info.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: AppColors.teal.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.teal.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              accepted
                  ? Icons.account_balance_rounded
                  : Icons.hourglass_top_rounded,
              size: 18,
              color: AppColors.teal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  accepted
                      ? 'With ${item.targetAuthorityName ?? 'Campus Authority'}'
                      : 'Submitted to ${item.targetAuthorityName ?? 'Campus Authority'}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teal,
                  ),
                ),
                Text(
                  accepted
                      ? 'Accepted · ${item.handoverLocation ?? 'Contact authority to collect'}'
                      : 'Submission pending authority confirmation',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMid(isDark),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: accepted
                  ? AppColors.resolvedColor.withOpacity(0.12)
                  : AppColors.warning.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            ),
            child: Text(
              accepted ? 'Confirmed' : 'Pending',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: accepted ? AppColors.resolvedColor : AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Claim Status Banner
// ─────────────────────────────────────────────────────────────────────────────

class _ClaimStatusBanner extends StatelessWidget {
  const _ClaimStatusBanner({required this.item, required this.isDark});
  final FoundItem item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final status = item.claimStatus;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: status.color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: status.color.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          Icon(status.icon, size: 18, color: status.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: status.color,
                  ),
                ),
                Text(
                  status.description,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMid(isDark),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (item.claimantName != null &&
              item.claimStatus != ClaimStatus.unclaimed) ...[
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: status.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Text(
                item.claimantDisplayName.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: status.color,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Verification Hint
// ─────────────────────────────────────────────────────────────────────────────

class _VerificationHint extends StatelessWidget {
  const _VerificationHint({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.warning.withOpacity(0.22)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 14,
            color: AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'This item has a verification question — only the true '
              'owner will know the answer.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMid(isDark),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Claim Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _ClaimBottomSheet extends StatefulWidget {
  const _ClaimBottomSheet({required this.item, required this.onClaim});
  final FoundItem item;
  final void Function(String name, String email) onClaim;

  @override
  State<_ClaimBottomSheet> createState() => _ClaimBottomSheetState();
}

class _ClaimBottomSheetState extends State<_ClaimBottomSheet> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();
  bool _isLoading = false;
  String? _answerError;

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _answerCtrl.dispose();
    super.dispose();
  }

  void _onSubmit() {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final answer = _answerCtrl.text.trim();

    if (name.isEmpty || email.isEmpty) return;

    // Phase 1 local verification
    if (widget.item.hasVerificationQuestion &&
        widget.item.verificationAnswer != null) {
      if (answer.toLowerCase() !=
          widget.item.verificationAnswer!.toLowerCase()) {
        setState(() => _answerError = 'Incorrect answer — try again');
        HapticFeedback.heavyImpact();
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _answerError = null;
    });

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        Navigator.pop(context);
        widget.onClaim(name, email);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: widget.item.hasVerificationQuestion ? 0.72 : 0.60,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (ctx, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSizes.radiusXl),
          ),
        ),
        child: ListView(
          controller: scrollCtrl,
          padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          children: [
            // Handle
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

            // Title
            Text(
              'Claim This Item',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textHigh(isDark),
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Fill in your details to submit a claim for "${widget.item.title}".',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textMid(isDark),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),

            // Verification question section
            if (widget.item.hasVerificationQuestion) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  border: Border.all(
                    color: AppColors.warning.withOpacity(0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.quiz_rounded,
                          size: 14,
                          color: AppColors.warning,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Verification Question',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.item.verificationQuestion ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHigh(isDark),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _InputField(
                ctrl: _answerCtrl,
                label: 'Your Answer',
                hint: 'Type your answer here',
                isDark: isDark,
                error: _answerError,
                onChanged: (_) => setState(() => _answerError = null),
              ),
              const SizedBox(height: 16),
            ],

            // Name
            _InputField(
              ctrl: _nameCtrl,
              label: 'Your Name',
              hint: 'e.g. Arjun Mehta',
              isDark: isDark,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),

            // Email
            _InputField(
              ctrl: _emailCtrl,
              label: 'College Email',
              hint: 'yourname@spit.ac.in',
              isDark: isDark,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 8),

            // Privacy note
            Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 12,
                  color: AppColors.textLow(isDark),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Your contact details are kept private and shared only '
                    'with the finder after verification.',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textLow(isDark),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Submit button
            AnimatedBuilder(
              animation: _nameCtrl,
              builder: (_, __) {
                final enabled =
                    _nameCtrl.text.trim().isNotEmpty &&
                    _emailCtrl.text.trim().isNotEmpty &&
                    !_isLoading;
                return ElevatedButton(
                  onPressed: enabled ? _onSubmit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.foundColor,
                    disabledBackgroundColor: AppColors.softBorder(isDark),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Submit Claim'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _InputField extends StatelessWidget {
  const _InputField({
    required this.ctrl,
    required this.label,
    required this.hint,
    required this.isDark,
    this.error,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
  });
  final TextEditingController ctrl;
  final String label;
  final String hint;
  final bool isDark;
  final String? error;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textMid(isDark),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          onChanged: onChanged,
          style: TextStyle(fontSize: 14, color: AppColors.textHigh(isDark)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textLow(isDark),
              fontSize: 14,
            ),
            errorText: error,
            filled: true,
            fillColor: AppColors.surface2(isDark),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              borderSide: BorderSide(color: AppColors.error, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
          ),
        ),
      ],
    );
  }
}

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
