// lib/core/models/audit_log_entry.dart
//
// FIXED: `userRoleFromKey(key)` → `UserRole.fromKey(key)`.
// The user's user_role.dart uses Dart 2.17+ enhanced enum static methods,
// so UserRole.fromKey() resolves correctly.

import 'package:flutter/material.dart';
import '../constants/user_role.dart';

// ─────────────────────────────────────────────────────────────────────────────
// AuditAction
// ─────────────────────────────────────────────────────────────────────────────

enum AuditAction {
  posted,
  submittedToAuthority,
  acceptedByAuthority,
  claimAttempted,
  claimVerified,
  identityRevealed,
  handoverConfirmed,
  claimRejected,
  resolved;

  String get label {
    switch (this) {
      case AuditAction.posted:               return 'Item Posted';
      case AuditAction.submittedToAuthority: return 'Submitted to Authority';
      case AuditAction.acceptedByAuthority:  return 'Accepted by Authority';
      case AuditAction.claimAttempted:       return 'Claim Attempted';
      case AuditAction.claimVerified:        return 'Claim Verified ✓';
      case AuditAction.identityRevealed:     return 'Identities Revealed';
      case AuditAction.handoverConfirmed:    return 'Handover Confirmed';
      case AuditAction.claimRejected:        return 'Claim Rejected';
      case AuditAction.resolved:             return 'Marked Resolved';
    }
  }

  IconData get icon {
    switch (this) {
      case AuditAction.posted:               return Icons.add_circle_rounded;
      case AuditAction.submittedToAuthority: return Icons.send_rounded;
      case AuditAction.acceptedByAuthority:  return Icons.security_rounded;
      case AuditAction.claimAttempted:       return Icons.lock_open_rounded;
      case AuditAction.claimVerified:        return Icons.verified_rounded;
      case AuditAction.identityRevealed:     return Icons.person_rounded;
      case AuditAction.handoverConfirmed:    return Icons.handshake_rounded;
      case AuditAction.claimRejected:        return Icons.cancel_rounded;
      case AuditAction.resolved:             return Icons.check_circle_rounded;
    }
  }

  Color get color {
    switch (this) {
      case AuditAction.posted:               return const Color(0xFF0EA5E9);
      case AuditAction.submittedToAuthority: return const Color(0xFF0D9488);
      case AuditAction.acceptedByAuthority:  return const Color(0xFF059669);
      case AuditAction.claimAttempted:       return const Color(0xFFF59E0B);
      case AuditAction.claimVerified:        return const Color(0xFF16A34A);
      case AuditAction.identityRevealed:     return const Color(0xFF6366F1);
      case AuditAction.handoverConfirmed:    return const Color(0xFF22C55E);
      case AuditAction.claimRejected:        return const Color(0xFFEF4444);
      case AuditAction.resolved:             return const Color(0xFF10B981);
    }
  }

  bool get isCustodyTransfer {
    switch (this) {
      case AuditAction.submittedToAuthority:
      case AuditAction.acceptedByAuthority:
      case AuditAction.handoverConfirmed:
        return true;
      default:
        return false;
    }
  }

  String get key {
    switch (this) {
      case AuditAction.posted:               return 'posted';
      case AuditAction.submittedToAuthority: return 'submitted_to_authority';
      case AuditAction.acceptedByAuthority:  return 'accepted_by_authority';
      case AuditAction.claimAttempted:       return 'claim_attempted';
      case AuditAction.claimVerified:        return 'claim_verified';
      case AuditAction.identityRevealed:     return 'identity_revealed';
      case AuditAction.handoverConfirmed:    return 'handover_confirmed';
      case AuditAction.claimRejected:        return 'claim_rejected';
      case AuditAction.resolved:             return 'resolved';
    }
  }

  static AuditAction fromKey(String key) {
    switch (key) {
      case 'submitted_to_authority': return AuditAction.submittedToAuthority;
      case 'accepted_by_authority':  return AuditAction.acceptedByAuthority;
      case 'claim_attempted':        return AuditAction.claimAttempted;
      case 'claim_verified':         return AuditAction.claimVerified;
      case 'identity_revealed':      return AuditAction.identityRevealed;
      case 'handover_confirmed':     return AuditAction.handoverConfirmed;
      case 'claim_rejected':         return AuditAction.claimRejected;
      case 'resolved':               return AuditAction.resolved;
      default:                       return AuditAction.posted;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// AuditLogEntry
// ─────────────────────────────────────────────────────────────────────────────

class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.timestamp,
    required this.action,
    required this.actorId,
    required this.actorName,
    required this.actorRole,
    this.fromHolder,
    this.toHolder,
    this.note,
  });

  final String      id;
  final DateTime    timestamp;
  final AuditAction action;
  final String      actorId;
  final String      actorName;
  final UserRole    actorRole;
  final String?     fromHolder;
  final String?     toHolder;
  final String?     note;

  String get formattedDateTime {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final local = timestamp.toLocal();
    final h = local.hour.toString().padLeft(2, '0');
    final m = local.minute.toString().padLeft(2, '0');
    return '${local.day} ${months[local.month - 1]}, $h:$m';
  }

  Map<String, dynamic> toJson() => {
    'id':        id,
    'timestamp': timestamp.toIso8601String(),
    'action':    action.key,
    'actorId':   actorId,
    'actorName': actorName,
    'actorRole': actorRole.key,
    if (fromHolder != null) 'fromHolder': fromHolder,
    if (toHolder   != null) 'toHolder':   toHolder,
    if (note       != null) 'note':       note,
  };

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) {
    return AuditLogEntry(
      id:         json['id']         as String,
      timestamp:  DateTime.parse(json['timestamp'] as String),
      action:     AuditAction.fromKey(json['action'] as String),
      actorId:    json['actorId']    as String,
      actorName:  json['actorName']  as String,
      actorRole:  UserRole.fromKey(json['actorRole'] as String),
      fromHolder: json['fromHolder'] as String?,
      toHolder:   json['toHolder']   as String?,
      note:       json['note']       as String?,
    );
  }

  AuditLogEntry copyWith({
    String?      id,
    DateTime?    timestamp,
    AuditAction? action,
    String?      actorId,
    String?      actorName,
    UserRole?    actorRole,
    String?      fromHolder,
    String?      toHolder,
    String?      note,
  }) => AuditLogEntry(
    id:         id         ?? this.id,
    timestamp:  timestamp  ?? this.timestamp,
    action:     action     ?? this.action,
    actorId:    actorId    ?? this.actorId,
    actorName:  actorName  ?? this.actorName,
    actorRole:  actorRole  ?? this.actorRole,
    fromHolder: fromHolder ?? this.fromHolder,
    toHolder:   toHolder   ?? this.toHolder,
    note:       note       ?? this.note,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuditLogEntry && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ─────────────────────────────────────────────────────────────────────────────
// AuditLogFactory
// ─────────────────────────────────────────────────────────────────────────────

abstract class AuditLogFactory {
  AuditLogFactory._();

  static String _id() => 'al_${DateTime.now().millisecondsSinceEpoch}';

  static AuditLogEntry posted({
    required String   actorId,
    required String   actorName,
    required UserRole actorRole,
    String?           note,
  }) => AuditLogEntry(
    id:        _id(),
    timestamp: DateTime.now().toUtc(),
    action:    AuditAction.posted,
    actorId:   actorId,
    actorName: actorName,
    actorRole: actorRole,
    toHolder:  actorName,
    note:      note ?? 'Item post created',
  );

  static AuditLogEntry submittedToAuthority({
    required String   actorId,
    required String   actorName,
    required UserRole actorRole,
    required String   fromHolder,
    required String   toHolder,
    String?           note,
  }) => AuditLogEntry(
    id:         _id(),
    timestamp:  DateTime.now().toUtc(),
    action:     AuditAction.submittedToAuthority,
    actorId:    actorId,
    actorName:  actorName,
    actorRole:  actorRole,
    fromHolder: fromHolder,
    toHolder:   toHolder,
    note:       note ?? 'Submitted to campus authority for safe keeping',
  );

  static AuditLogEntry acceptedByAuthority({
    required String   actorId,
    required String   actorName,
    required UserRole actorRole,
    required String   fromHolder,
    required String   toHolder,
    String?           note,
  }) => AuditLogEntry(
    id:         _id(),
    timestamp:  DateTime.now().toUtc(),
    action:     AuditAction.acceptedByAuthority,
    actorId:    actorId,
    actorName:  actorName,
    actorRole:  actorRole,
    fromHolder: fromHolder,
    toHolder:   toHolder,
    note:       note ?? 'Item accepted and is now in authority custody',
  );

  static AuditLogEntry claimAttempted({
    required String   actorId,
    required String   actorName,
    UserRole          actorRole = UserRole.student,
    String?           note,
  }) => AuditLogEntry(
    id:        _id(),
    timestamp: DateTime.now().toUtc(),
    action:    AuditAction.claimAttempted,
    actorId:   actorId,
    actorName: actorName,
    actorRole: actorRole,
    note:      note ?? 'Verification question answered',
  );

  static AuditLogEntry claimVerified({
    required String   actorId,
    required String   actorName,
    UserRole          actorRole = UserRole.student,
    String?           note,
  }) => AuditLogEntry(
    id:        _id(),
    timestamp: DateTime.now().toUtc(),
    action:    AuditAction.claimVerified,
    actorId:   actorId,
    actorName: actorName,
    actorRole: actorRole,
    note:      note ?? 'Verification passed — chat unlocked for both parties',
  );

  static AuditLogEntry identityRevealed({
    required String   actorId,
    required String   actorName,
    UserRole          actorRole = UserRole.system,
    String?           note,
  }) => AuditLogEntry(
    id:        _id(),
    timestamp: DateTime.now().toUtc(),
    action:    AuditAction.identityRevealed,
    actorId:   actorId,
    actorName: actorName,
    actorRole: actorRole,
    note:      note ?? 'Real identities of finder and claimant revealed',
  );

  static AuditLogEntry handoverConfirmed({
    required String   actorId,
    required String   actorName,
    required UserRole actorRole,
    required String   fromHolder,
    required String   toHolder,
    String?           note,
  }) => AuditLogEntry(
    id:         _id(),
    timestamp:  DateTime.now().toUtc(),
    action:     AuditAction.handoverConfirmed,
    actorId:    actorId,
    actorName:  actorName,
    actorRole:  actorRole,
    fromHolder: fromHolder,
    toHolder:   toHolder,
    note:       note ?? 'Physical handover confirmed — item returned to owner',
  );

  static AuditLogEntry claimRejected({
    required String   actorId,
    required String   actorName,
    UserRole          actorRole = UserRole.system,
    String?           note,
  }) => AuditLogEntry(
    id:        _id(),
    timestamp: DateTime.now().toUtc(),
    action:    AuditAction.claimRejected,
    actorId:   actorId,
    actorName: actorName,
    actorRole: actorRole,
    note:      note ?? 'Claim rejected — verification answer did not match',
  );

  static AuditLogEntry resolved({
    required String   actorId,
    required String   actorName,
    UserRole          actorRole = UserRole.admin,
    String?           note,
  }) => AuditLogEntry(
    id:        _id(),
    timestamp: DateTime.now().toUtc(),
    action:    AuditAction.resolved,
    actorId:   actorId,
    actorName: actorName,
    actorRole: actorRole,
    note:      note ?? 'Item manually marked as resolved by admin',
  );
}