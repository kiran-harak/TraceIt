// lib/features/found_items/domain/found_item_model.dart
//
// UPDATED — complete model with authority submission, claim flow,
// verification question, anonymous identity, and audit trail fields.
// ClaimStatus is defined here so it is co-located with FoundItem.
//
// Phase 2: add fromFirestore / toFirestore and Equatable.

import 'package:flutter/material.dart';
import '../../../../core/constants/user_role.dart';
import '../../../../core/models/audit_log_entry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ClaimStatus
// ─────────────────────────────────────────────────────────────────────────────

enum ClaimStatus {
  /// No one has claimed yet.
  unclaimed,

  /// Someone answered the verification question but the answer has not been
  /// confirmed yet — waiting for system / admin approval.
  pendingVerification,

  /// Verification passed — chat is unlocked for finder and claimant.
  verified,

  /// Physical handover confirmed by the finder or the authority.
  handedOver;

  // ── Display ────────────────────────────────────────────────────────────

  String get label {
    switch (this) {
      case ClaimStatus.unclaimed:
        return 'Unclaimed';
      case ClaimStatus.pendingVerification:
        return 'Pending Verification';
      case ClaimStatus.verified:
        return 'Claim Verified';
      case ClaimStatus.handedOver:
        return 'Returned to Owner';
    }
  }

  String get description {
    switch (this) {
      case ClaimStatus.unclaimed:
        return 'No one has claimed this item yet.';
      case ClaimStatus.pendingVerification:
        return 'A claim was submitted and is awaiting verification.';
      case ClaimStatus.verified:
        return 'Claim verified — chat is live between finder and claimant.';
      case ClaimStatus.handedOver:
        return 'Item has been physically returned to its owner.';
    }
  }

  IconData get icon {
    switch (this) {
      case ClaimStatus.unclaimed:
        return Icons.help_outline_rounded;
      case ClaimStatus.pendingVerification:
        return Icons.hourglass_top_rounded;
      case ClaimStatus.verified:
        return Icons.verified_rounded;
      case ClaimStatus.handedOver:
        return Icons.check_circle_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ClaimStatus.unclaimed:
        return const Color(0xFF6B7280); // gray
      case ClaimStatus.pendingVerification:
        return const Color(0xFFF59E0B); // amber
      case ClaimStatus.verified:
        return const Color(0xFF16A34A); // green
      case ClaimStatus.handedOver:
        return const Color(0xFF10B981); // emerald
    }
  }

  // ── Serialisation ────────────────────────────────────────────────────────

  String get key {
    switch (this) {
      case ClaimStatus.unclaimed:
        return 'unclaimed';
      case ClaimStatus.pendingVerification:
        return 'pending_verification';
      case ClaimStatus.verified:
        return 'verified';
      case ClaimStatus.handedOver:
        return 'handed_over';
    }
  }

  static ClaimStatus fromKey(String key) {
    switch (key) {
      case 'pending_verification':
        return ClaimStatus.pendingVerification;
      case 'verified':
        return ClaimStatus.verified;
      case 'handed_over':
        return ClaimStatus.handedOver;
      default:
        return ClaimStatus.unclaimed;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FoundItem
// ─────────────────────────────────────────────────────────────────────────────

class FoundItem {
  const FoundItem({
    // ── Core ──────────────────────────────────────────────────────────────
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.date,
    required this.reporterName,
    required this.reporterAvatar,
    required this.status,
    this.contactEmail,
    this.handoverLocation,
    this.reporterRole = UserRole.student,
    this.reporterId,

    // ── Authority submission ──────────────────────────────────────────────
    this.submitToAuthority = false,
    this.targetAuthorityId,
    this.targetAuthorityName,
    this.currentHolder,
    this.currentHolderRole,
    this.authorityAcceptedAt,

    // ── Verification ─────────────────────────────────────────────────────
    this.verificationQuestion,
    this.verificationAnswer,

    // ── Claim flow ────────────────────────────────────────────────────────
    this.claimStatus = ClaimStatus.unclaimed,
    this.claimantId,
    this.claimantName,
    this.isIdentityRevealed = false,
    this.handoverConfirmedAt,

    // ── Audit trail ───────────────────────────────────────────────────────
    this.auditTrail = const [],

    // ── Image ─────────────────────────────────────────────────────────────
    this.imageUrl,
  });

  // ── Core fields ──────────────────────────────────────────────────────────

  /// Unique item ID (Firestore document ID in Phase 2).
  final String id;

  final String title;
  final String description;

  /// Category string matching one of the _kCategories list.
  final String category;

  /// Human-readable zone name (e.g. "Canteen", "Library").
  final String location;

  /// Date the item was found (not when the post was created).
  final DateTime date;

  /// Display name of the person who found and posted the item.
  final String reporterName;

  /// 2-letter initials used as fallback avatar.
  final String reporterAvatar;

  /// 'unclaimed' | 'claimed' — broad status for list filtering.
  final String status;

  /// Contact email of the finder (optional — may be hidden until identity reveal).
  final String? contactEmail;

  /// Where the item can be physically collected (e.g. "Library Help Desk").
  final String? handoverLocation;

  /// Role of the person who found the item.
  final UserRole reporterRole;

  /// UID of the finder (for Firestore queries in Phase 2).
  final String? reporterId;

  // ── Authority submission fields ───────────────────────────────────────────

  /// True if the finder chose to hand the item to a campus authority.
  final bool submitToAuthority;

  /// ID of the chosen authority (matches an [AuthorityProfile.id]).
  final String? targetAuthorityId;

  /// Display name of the chosen authority.
  final String? targetAuthorityName;

  /// Name of whoever physically holds the item right now.
  final String? currentHolder;

  /// Role of the current holder.
  final UserRole? currentHolderRole;

  /// UTC timestamp when the authority confirmed receipt. Null = pending.
  final DateTime? authorityAcceptedAt;

  // ── Verification fields ───────────────────────────────────────────────────

  /// Optional question that only the true owner can answer.
  /// Shown as a hint on the detail screen ("This item has a verification question").
  /// The actual question text is revealed in the claim sheet.
  final String? verificationQuestion;

  /// Expected answer (case-insensitive, trimmed).
  /// NEVER sent to the client — only compared server-side in Phase 2.
  /// In Phase 1, stored locally only for demo purposes.
  final String? verificationAnswer;

  // ── Claim flow fields ─────────────────────────────────────────────────────

  /// Current claim state machine position.
  final ClaimStatus claimStatus;

  /// UID of the claimant (hidden until [isIdentityRevealed] is true).
  final String? claimantId;

  /// Display name of the claimant (hidden until [isIdentityRevealed] is true).
  final String? claimantName;

  /// True once both parties have consented to reveal real identities.
  final bool isIdentityRevealed;

  /// UTC timestamp of confirmed physical handover.
  final DateTime? handoverConfirmedAt;

  // ── Audit trail ───────────────────────────────────────────────────────────

  /// Ordered (oldest-first) list of audit log entries for this item.
  final List<AuditLogEntry> auditTrail;

  /// Optional image URL uploaded to Supabase Storage.
  final String? imageUrl;

  // ─────────────────────────────────────────────────────────────────────────
  // Computed getters
  // ─────────────────────────────────────────────────────────────────────────

  /// Item is physically with an authority AND that authority has confirmed.
  bool get isWithAuthority => submitToAuthority && authorityAcceptedAt != null;

  /// Chat between finder and claimant is unlocked.
  bool get isChatUnlocked =>
      claimStatus == ClaimStatus.verified ||
      claimStatus == ClaimStatus.handedOver;

  /// Item has been physically handed back to its owner.
  bool get isHandedOver => claimStatus == ClaimStatus.handedOver;

  bool get isUnclaimed => claimStatus == ClaimStatus.unclaimed;
  bool get isClaimed => claimStatus != ClaimStatus.unclaimed;

  /// True when a non-empty verification question exists.
  bool get hasVerificationQuestion =>
      verificationQuestion != null && verificationQuestion!.trim().isNotEmpty;

  /// Returns true if [input] matches the expected [verificationAnswer]
  /// (case-insensitive, trimmed). Always returns true when no answer is set.
  bool checkVerificationAnswer(String input) {
    if (verificationAnswer == null) return true;
    return input.trim().toLowerCase() ==
        verificationAnswer!.trim().toLowerCase();
  }

  /// Display-safe claimant name:
  /// shows real name only after identity is revealed, otherwise "Anonymous Claimer".
  String get claimantDisplayName =>
      isIdentityRevealed ? (claimantName ?? 'Unknown') : 'Anonymous Claimer';

  /// Display-safe finder name used from the claimant's perspective:
  /// always anonymous until identities are revealed.
  String get finderDisplayName =>
      isIdentityRevealed ? reporterName : 'Anonymous Finder';

  /// Relative human-readable time (e.g. "2h ago", "3d ago").
  String get timeAgo {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  /// Material icon for the item based on [category].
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

  FoundItem copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? location,
    DateTime? date,
    String? reporterName,
    String? reporterAvatar,
    String? status,
    String? contactEmail,
    String? handoverLocation,
    UserRole? reporterRole,
    String? reporterId,
    String? imageUrl,
    bool? submitToAuthority,
    String? targetAuthorityId,
    String? targetAuthorityName,
    String? currentHolder,
    UserRole? currentHolderRole,
    DateTime? authorityAcceptedAt,
    String? verificationQuestion,
    String? verificationAnswer,
    ClaimStatus? claimStatus,
    String? claimantId,
    String? claimantName,
    bool? isIdentityRevealed,
    DateTime? handoverConfirmedAt,
    List<AuditLogEntry>? auditTrail,
  }) {
    return FoundItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      date: date ?? this.date,
      reporterName: reporterName ?? this.reporterName,
      reporterAvatar: reporterAvatar ?? this.reporterAvatar,
      status: status ?? this.status,
      contactEmail: contactEmail ?? this.contactEmail,
      handoverLocation: handoverLocation ?? this.handoverLocation,
      reporterRole: reporterRole ?? this.reporterRole,
      reporterId: reporterId ?? this.reporterId,
      imageUrl: imageUrl ?? this.imageUrl,
      submitToAuthority: submitToAuthority ?? this.submitToAuthority,
      targetAuthorityId: targetAuthorityId ?? this.targetAuthorityId,
      targetAuthorityName: targetAuthorityName ?? this.targetAuthorityName,
      currentHolder: currentHolder ?? this.currentHolder,
      currentHolderRole: currentHolderRole ?? this.currentHolderRole,
      authorityAcceptedAt: authorityAcceptedAt ?? this.authorityAcceptedAt,
      verificationQuestion: verificationQuestion ?? this.verificationQuestion,
      verificationAnswer: verificationAnswer ?? this.verificationAnswer,
      claimStatus: claimStatus ?? this.claimStatus,
      claimantId: claimantId ?? this.claimantId,
      claimantName: claimantName ?? this.claimantName,
      isIdentityRevealed: isIdentityRevealed ?? this.isIdentityRevealed,
      handoverConfirmedAt: handoverConfirmedAt ?? this.handoverConfirmedAt,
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
    'date': date.toIso8601String(),
    'reporterName': reporterName,
    'reporterAvatar': reporterAvatar,
    'status': status,
    if (contactEmail != null) 'contactEmail': contactEmail,
    if (handoverLocation != null) 'handoverLocation': handoverLocation,
    'reporterRole': reporterRole.key,
    if (reporterId != null) 'reporterId': reporterId,
    if (imageUrl != null) 'imageUrl': imageUrl,
    'submitToAuthority': submitToAuthority,
    if (targetAuthorityId != null) 'targetAuthorityId': targetAuthorityId,
    if (targetAuthorityName != null) 'targetAuthorityName': targetAuthorityName,
    if (currentHolder != null) 'currentHolder': currentHolder,
    if (currentHolderRole != null) 'currentHolderRole': currentHolderRole!.key,
    if (authorityAcceptedAt != null)
      'authorityAcceptedAt': authorityAcceptedAt!.toIso8601String(),
    if (verificationQuestion != null)
      'verificationQuestion': verificationQuestion,
    // NOTE: verificationAnswer is INTENTIONALLY excluded from toJson.
    // It must only be compared server-side via Cloud Functions in Phase 2.
    'claimStatus': claimStatus.key,
    if (claimantId != null) 'claimantId': claimantId,
    if (claimantName != null) 'claimantName': claimantName,
    'isIdentityRevealed': isIdentityRevealed,
    if (handoverConfirmedAt != null)
      'handoverConfirmedAt': handoverConfirmedAt!.toIso8601String(),
    'auditTrail': auditTrail.map((e) => e.toJson()).toList(),
  };

  factory FoundItem.fromJson(Map<String, dynamic> json) {
    // Support both snake_case (Supabase PostgREST) and camelCase (legacy) keys
    return FoundItem(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      location: json['location'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      reporterName: (json['reporter_name'] ?? json['reporterName'] ?? '') as String,
      reporterAvatar: (json['reporter_avatar'] ?? json['reporterAvatar'] ?? '?') as String,
      status: (json['status'] ?? 'available') as String,
      contactEmail: (json['contact_email'] ?? json['contactEmail']) as String?,
      handoverLocation: (json['handover_location'] ?? json['handoverLocation']) as String?,
      reporterRole: UserRole.fromKey(
        (json['reporter_role'] ?? json['reporterRole'] ?? 'student') as String,
      ),
      reporterId: (json['reporter_id'] ?? json['reporterId']) as String?,
      imageUrl: (json['image_url'] ?? json['imageUrl']) as String?,
      submitToAuthority:
          (json['submit_to_authority'] ?? json['submitToAuthority'] ?? false) as bool,
      targetAuthorityId: (json['target_authority_id'] ?? json['targetAuthorityId']) as String?,
      targetAuthorityName: (json['target_authority_name'] ?? json['targetAuthorityName']) as String?,
      currentHolder: (json['current_holder'] ?? json['currentHolder']) as String?,
      currentHolderRole: (json['current_holder_role'] ?? json['currentHolderRole']) != null
          ? UserRole.fromKey(
              (json['current_holder_role'] ?? json['currentHolderRole']) as String,
            )
          : null,
      authorityAcceptedAt: (json['authority_accepted_at'] ?? json['authorityAcceptedAt']) != null
          ? DateTime.parse(
              (json['authority_accepted_at'] ?? json['authorityAcceptedAt']) as String,
            )
          : null,
      verificationQuestion:
          (json['verification_question'] ?? json['verificationQuestion']) as String?,
      verificationAnswer:
          (json['verification_answer'] ?? json['verificationAnswer']) as String?,
      claimStatus: ClaimStatus.fromKey(
        (json['claim_status'] ?? json['claimStatus'] ?? 'unclaimed') as String,
      ),
      claimantId: (json['claimant_id'] ?? json['claimantId']) as String?,
      claimantName: (json['claimant_name'] ?? json['claimantName']) as String?,
      isIdentityRevealed:
          (json['is_identity_revealed'] ?? json['isIdentityRevealed'] ?? false) as bool,
      handoverConfirmedAt: (json['handover_confirmed_at'] ?? json['handoverConfirmedAt']) != null
          ? DateTime.parse(
              (json['handover_confirmed_at'] ?? json['handoverConfirmedAt']) as String,
            )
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
      other is FoundItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'FoundItem(id: $id, title: $title, '
      'claimStatus: ${claimStatus.key})';
}
