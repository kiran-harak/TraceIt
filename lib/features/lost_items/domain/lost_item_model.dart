// lib/features/lost_items/domain/lost_item_model.dart
//
// UPDATED — full parity with FoundItem. Includes audit trail, LostItemStatus
// enum, match linking, and complete serialisation.
//
// Phase 2: add fromFirestore / toFirestore and Equatable.

import 'package:flutter/material.dart';
import '../../../../core/constants/user_role.dart';
import '../../../../core/models/audit_log_entry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// LostItemStatus
// ─────────────────────────────────────────────────────────────────────────────

enum LostItemStatus {
  /// Still searching — no match found.
  active,

  /// A found item has been matched to this lost post.
  matched,

  /// Owner has confirmed they got their item back — post closed.
  resolved;

  // ── Display ────────────────────────────────────────────────────────────

  String get label {
    switch (this) {
      case LostItemStatus.active:
        return 'Still Looking';
      case LostItemStatus.matched:
        return 'Match Found!';
      case LostItemStatus.resolved:
        return 'Resolved';
    }
  }

  String get description {
    switch (this) {
      case LostItemStatus.active:
        return 'This item has not been found yet. Keep an eye on notifications.';
      case LostItemStatus.matched:
        return 'A found item matching your description has been located. Check the match.';
      case LostItemStatus.resolved:
        return 'Item has been returned to the owner. Post is now closed.';
    }
  }

  IconData get icon {
    switch (this) {
      case LostItemStatus.active:
        return Icons.search_rounded;
      case LostItemStatus.matched:
        return Icons.link_rounded;
      case LostItemStatus.resolved:
        return Icons.check_circle_rounded;
    }
  }

  Color get color {
    switch (this) {
      case LostItemStatus.active:
        return const Color(0xFFEA580C); // Orange-600
      case LostItemStatus.matched:
        return const Color(0xFF2563EB); // Indigo-600
      case LostItemStatus.resolved:
        return const Color(0xFF16A34A); // Green-600
    }
  }

  // ── Serialisation ────────────────────────────────────────────────────────

  String get key {
    switch (this) {
      case LostItemStatus.active:
        return 'active';
      case LostItemStatus.matched:
        return 'matched';
      case LostItemStatus.resolved:
        return 'resolved';
    }
  }

  static LostItemStatus fromKey(String key) {
    switch (key) {
      case 'matched':
        return LostItemStatus.matched;
      case 'resolved':
        return LostItemStatus.resolved;
      default:
        return LostItemStatus.active;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LostItem
// ─────────────────────────────────────────────────────────────────────────────

class LostItem {
  const LostItem({
    // ── Core ──────────────────────────────────────────────────────────────
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.dateLost,
    required this.reporterName,
    required this.reporterAvatar,
    this.contactEmail,
    this.reward,
    this.reporterRole = UserRole.student,
    this.reporterId,

    // ── Status ────────────────────────────────────────────────────────────
    this.lostStatus = LostItemStatus.active,

    // ── Match ─────────────────────────────────────────────────────────────
    this.matchedFoundItemId,
    this.matchedFoundItemTitle,
    this.matchedAt,
    this.matchConfirmedByOwner = false,

    // ── Resolution ────────────────────────────────────────────────────────
    this.resolvedAt,

    // ── Audit trail ───────────────────────────────────────────────────────
    this.auditTrail = const [],

    // ── Image ─────────────────────────────────────────────────────────────
    this.imageUrl,
  });

  // ── Core ─────────────────────────────────────────────────────────────────

  /// Unique item ID.
  final String id;

  final String title;
  final String description;

  /// Category string (matches _kCategories in create_post_screen).
  final String category;

  /// Zone / area where the item was lost.
  final String location;

  /// Date the item was lost (user-reported).
  final DateTime dateLost;

  /// Display name of the person who lost the item.
  final String reporterName;

  /// 2-letter initials for fallback avatar.
  final String reporterAvatar;

  /// Contact email (optional).
  final String? contactEmail;

  /// Optional reward text (e.g. "₹200", "Treat at canteen").
  final String? reward;

  /// Role of the person who posted the lost report.
  final UserRole reporterRole;

  /// UID of the owner for Firestore queries (Phase 2).
  final String? reporterId;

  // ── Status ───────────────────────────────────────────────────────────────

  /// Current state of the lost item post.
  final LostItemStatus lostStatus;

  // ── Match fields ─────────────────────────────────────────────────────────

  /// ID of the found item that has been matched to this lost post.
  /// Null until a match is established.
  final String? matchedFoundItemId;

  /// Display title of the matched found item (cached for quick display).
  final String? matchedFoundItemTitle;

  /// UTC timestamp when the match was created (by AI or manually).
  final DateTime? matchedAt;

  /// True once the owner explicitly confirms the matched found item
  /// is indeed theirs. Triggers the claim flow on the found item.
  final bool matchConfirmedByOwner;

  // ── Resolution ────────────────────────────────────────────────────────────

  /// UTC timestamp when the owner confirmed item was returned.
  final DateTime? resolvedAt;

  // ── Audit trail ───────────────────────────────────────────────────────────

  /// Ordered (oldest-first) audit log entries for this lost item.
  final List<AuditLogEntry> auditTrail;

  /// Optional image URL uploaded to Supabase Storage.
  final String? imageUrl;

  // ─────────────────────────────────────────────────────────────────────────
  // Computed getters
  // ─────────────────────────────────────────────────────────────────────────

  /// True if the post has been matched to a found item.
  bool get isMatched => matchedFoundItemId != null;

  /// True if the owner has been re-united with the item.
  bool get isResolved => lostStatus == LostItemStatus.resolved;

  /// True if this post is still open and searching.
  bool get isActive => lostStatus == LostItemStatus.active;

  /// True if a reward was offered.
  bool get hasReward => reward != null && reward!.trim().isNotEmpty;

  /// Relative human-readable time since the item was reported lost.
  String get timeAgo {
    final diff = DateTime.now().difference(dateLost);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  /// Relative time since match was made (null-safe).
  String? get matchTimeAgo {
    if (matchedAt == null) return null;
    final diff = DateTime.now().difference(matchedAt!);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  /// Material icon based on [category].
  IconData get icon {
    switch (category.toLowerCase()) {
      case 'electronics':
        return Icons.devices_rounded;
      case 'accessories':
        return Icons.watch_rounded;
      case 'stationery':
        return Icons.edit_rounded;
      case 'books':
        return Icons.book_rounded;
      case 'clothing':
        return Icons.checkroom_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'jewellery':
        return Icons.diamond_rounded;
      case 'documents':
        return Icons.description_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // copyWith
  // ─────────────────────────────────────────────────────────────────────────

  LostItem copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? location,
    DateTime? dateLost,
    String? reporterName,
    String? reporterAvatar,
    String? contactEmail,
    String? reward,
    UserRole? reporterRole,
    String? reporterId,
    String? imageUrl,
    LostItemStatus? lostStatus,
    String? matchedFoundItemId,
    String? matchedFoundItemTitle,
    DateTime? matchedAt,
    bool? matchConfirmedByOwner,
    DateTime? resolvedAt,
    List<AuditLogEntry>? auditTrail,
  }) {
    return LostItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      dateLost: dateLost ?? this.dateLost,
      reporterName: reporterName ?? this.reporterName,
      reporterAvatar: reporterAvatar ?? this.reporterAvatar,
      contactEmail: contactEmail ?? this.contactEmail,
      reward: reward ?? this.reward,
      reporterRole: reporterRole ?? this.reporterRole,
      reporterId: reporterId ?? this.reporterId,
      imageUrl: imageUrl ?? this.imageUrl,
      lostStatus: lostStatus ?? this.lostStatus,
      matchedFoundItemId: matchedFoundItemId ?? this.matchedFoundItemId,
      matchedFoundItemTitle:
          matchedFoundItemTitle ?? this.matchedFoundItemTitle,
      matchedAt: matchedAt ?? this.matchedAt,
      matchConfirmedByOwner:
          matchConfirmedByOwner ?? this.matchConfirmedByOwner,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      auditTrail: auditTrail ?? this.auditTrail,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Serialisation (Phase 2 — Firestore)
  // ─────────────────────────────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'location': location,
    'dateLost': dateLost.toIso8601String(),
    'reporterName': reporterName,
    'reporterAvatar': reporterAvatar,
    if (contactEmail != null) 'contactEmail': contactEmail,
    if (reward != null) 'reward': reward,
    'reporterRole': reporterRole.key,
    if (reporterId != null) 'reporterId': reporterId,
    if (imageUrl != null) 'imageUrl': imageUrl,
    'lostStatus': lostStatus.key,
    if (matchedFoundItemId != null) 'matchedFoundItemId': matchedFoundItemId,
    if (matchedFoundItemTitle != null)
      'matchedFoundItemTitle': matchedFoundItemTitle,
    if (matchedAt != null) 'matchedAt': matchedAt!.toIso8601String(),
    'matchConfirmedByOwner': matchConfirmedByOwner,
    if (resolvedAt != null) 'resolvedAt': resolvedAt!.toIso8601String(),
    'auditTrail': auditTrail.map((e) => e.toJson()).toList(),
  };

  factory LostItem.fromJson(Map<String, dynamic> json) {
    // Support both snake_case (Supabase) and camelCase (legacy) keys
    return LostItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      location: json['location'] as String? ?? '',
      dateLost: DateTime.parse(
        (json['date_lost'] ?? json['dateLost']) as String,
      ),
      reporterName: (json['reporter_name'] ?? json['reporterName'] ?? '') as String,
      reporterAvatar: (json['reporter_avatar'] ?? json['reporterAvatar'] ?? '?') as String,
      contactEmail: (json['contact_email'] ?? json['contactEmail']) as String?,
      reward: json['reward'] as String?,
      reporterRole: UserRole.fromKey(
        (json['reporter_role'] ?? json['reporterRole'] ?? 'student') as String,
      ),
      reporterId: (json['reporter_id'] ?? json['reporterId']) as String?,
      imageUrl: (json['image_url'] ?? json['imageUrl']) as String?,
      lostStatus: LostItemStatus.fromKey(
        (json['lost_status'] ?? json['lostStatus'] ?? 'active') as String,
      ),
      matchedFoundItemId: (json['matched_found_item_id'] ?? json['matchedFoundItemId']) as String?,
      matchedFoundItemTitle: (json['matched_found_item_title'] ?? json['matchedFoundItemTitle']) as String?,
      matchedAt: (json['matched_at'] ?? json['matchedAt']) != null
          ? DateTime.parse((json['matched_at'] ?? json['matchedAt']) as String)
          : null,
      matchConfirmedByOwner:
          (json['match_confirmed_by_owner'] ?? json['matchConfirmedByOwner'] ?? false) as bool,
      resolvedAt: (json['resolved_at'] ?? json['resolvedAt']) != null
          ? DateTime.parse((json['resolved_at'] ?? json['resolvedAt']) as String)
          : null,
      auditTrail:
          (json['audit_trail'] ?? json['auditTrail'] as List<dynamic>?)
              ?.map((e) => AuditLogEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }


  // ─────────────────────────────────────────────────────────────────────────
  // Equality
  // ─────────────────────────────────────────────────────────────────────────

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LostItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'LostItem(id: $id, title: $title, status: ${lostStatus.key})';
}


