// lib/features/found_items/presentation/widgets/found_item_card.dart
//
// UPDATED — ClaimStatus chip, authority badge, stagger animation,
// press-scale feedback, compact match indicator.
//
// Place at: lib/features/found_items/presentation/widgets/found_item_card.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../domain/found_item_model.dart';
import '../screens/found_item_detail_screen.dart';

class FoundItemCard extends StatefulWidget {
  const FoundItemCard({super.key, required this.item, this.animationIndex = 0});

  final FoundItem item;
  final int animationIndex;

  @override
  State<FoundItemCard> createState() => _FoundItemCardState();
}

class _FoundItemCardState extends State<FoundItemCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.animationIndex * 60), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTap() {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, anim, __) => FoundItemDetailScreen(item: widget.item),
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

  List<Color> get _iconGradient {
    switch (widget.item.claimStatus) {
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final item = widget.item;

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            _onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.97 : 1.0,
            duration: AppSizes.durationFast,
            curve: Curves.easeOut,
            child: Container(
              margin: const EdgeInsets.only(bottom: AppSizes.cardGap),
              decoration: BoxDecoration(
                color: AppColors.surface(isDark),
                borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                border: Border.all(
                  color: item.claimStatus == ClaimStatus.unclaimed
                      ? AppColors.softBorder(isDark)
                      : item.claimStatus.color.withOpacity(0.22),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.14 : 0.045),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ───────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon container with status ring
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: _iconGradient,
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                item.icon,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            // Authority dot
                            if (item.submitToAuthority)
                              Positioned(
                                right: -3,
                                top: -3,
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: AppColors.teal,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.surface(isDark),
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_rounded,
                                    size: 7,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),

                        // Title + meta
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textHigh(isDark),
                                        letterSpacing: -0.2,
                                        height: 1.25,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _ClaimChip(status: item.claimStatus),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_rounded,
                                    size: 11,
                                    color: AppColors.foundColor,
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      item.location,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textMid(isDark),
                                        fontWeight: FontWeight.w500,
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
                      ],
                    ),
                  ),

                  // ── Authority banner (compact) ──────────────────────
                  if (item.submitToAuthority)
                    _CompactAuthorityBadge(item: item, isDark: isDark),

                  // ── Footer ───────────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                    child: Row(
                      children: [
                        // Reporter avatar
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.foundColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            item.reporterAvatar,
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              color: AppColors.foundColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          item.reporterName,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMid(isDark),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),

                        // Category chip
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.foundColor.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusFull,
                            ),
                          ),
                          child: Text(
                            item.category,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.foundColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Time ago
                        Text(
                          item.timeAgo,
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.textLow(isDark),
                            fontWeight: FontWeight.w500,
                          ),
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

// ─────────────────────────────────────────────────────────────────────────────
// Claim Status Chip
// ─────────────────────────────────────────────────────────────────────────────

class _ClaimChip extends StatelessWidget {
  const _ClaimChip({required this.status});
  final ClaimStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: status.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 9, color: status.color),
          const SizedBox(width: 3),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: status.color,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Compact Authority Badge
// ─────────────────────────────────────────────────────────────────────────────

class _CompactAuthorityBadge extends StatelessWidget {
  const _CompactAuthorityBadge({required this.item, required this.isDark});
  final FoundItem item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.teal.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.teal.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.account_balance_rounded,
            size: 12,
            color: AppColors.teal,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              item.isWithAuthority
                  ? 'Confirmed with ${item.targetAuthorityName ?? 'Authority'} · ${item.handoverLocation ?? ''}'
                  : 'Submitted to ${item.targetAuthorityName ?? 'Campus Authority'} — pending',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.teal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: item.isWithAuthority
                  ? AppColors.resolvedColor.withOpacity(0.12)
                  : AppColors.warning.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            ),
            child: Text(
              item.isWithAuthority ? '✓' : '…',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: item.isWithAuthority
                    ? AppColors.resolvedColor
                    : AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
