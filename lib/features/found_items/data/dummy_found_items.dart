// lib/features/found_items/data/dummy_found_items.dart
//
// UPDATED — 7 realistic SPIT campus found items using all new model fields:
// ClaimStatus, authority submission, verification questions, audit trails.
//
// Cross-references:
//   found003 → matched to LostItem lost006 (Blue Hydro Flask)
//   found004 → matched to LostItem lost003 (Green Notebook)
//   found_calc_007 → matched to LostItem lost002 (Calculator)
//
// Place at: lib/features/found_items/data/dummy_found_items.dart

import '../domain/found_item_model.dart';
import '../../../core/constants/user_role.dart';
import '../../../core/models/audit_log_entry.dart';

abstract class DummyFoundItems {
  DummyFoundItems._();

  static final List<FoundItem> all = [
    // ── 1. AirPods Pro — unclaimed, submitted to security office ─────────
    FoundItem(
      id: 'found001',
      title: 'Apple AirPods Pro (White Case)',
      description:
          'Found a pair of AirPods Pro in a white charging case near '
          'the canteen exit. The case has a small dent near the bottom and '
          'a sticker with a name on it. Battery is at 60%.',
      category: 'Electronics',
      location: 'Canteen Exit',
      date: DateTime.now().subtract(const Duration(hours: 2, minutes: 30)),
      reporterName: 'Riya Sharma',
      reporterAvatar: 'RS',
      status: 'unclaimed',
      handoverLocation: 'Security Office — Ground Floor',
      reporterRole: UserRole.student,
      reporterId: 'stu_rs_007',
      submitToAuthority: true,
      targetAuthorityId: 'auth_security_01',
      targetAuthorityName: 'Security Office',
      currentHolder: 'Security Office',
      currentHolderRole: UserRole.securityGuard,
      authorityAcceptedAt: DateTime.now().subtract(const Duration(hours: 2)),
      verificationQuestion: 'What is written on the sticker on the case?',
      verificationAnswer: 'arjun',
      claimStatus: ClaimStatus.unclaimed,
      auditTrail: [
        AuditLogEntry(
          id: 'al_f001_1',
          timestamp: DateTime.now().subtract(
            const Duration(hours: 2, minutes: 30),
          ),
          action: AuditAction.posted,
          actorId: 'stu_rs_007',
          actorName: 'Riya Sharma',
          actorRole: UserRole.student,
          note: 'Found item reported near canteen exit',
        ),
        AuditLogEntry(
          id: 'al_f001_2',
          timestamp: DateTime.now().subtract(
            const Duration(hours: 2, minutes: 20),
          ),
          action: AuditAction.submittedToAuthority,
          actorId: 'stu_rs_007',
          actorName: 'Riya Sharma',
          actorRole: UserRole.student,
          toHolder: 'Security Office',
          note: 'Item handed to Security Office for safe keeping',
        ),
        AuditLogEntry(
          id: 'al_f001_3',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          action: AuditAction.acceptedByAuthority,
          actorId: 'auth_security_01',
          actorName: 'Security Office',
          actorRole: UserRole.securityGuard,
          note: 'Item received and logged — Reference #SEC-2026-041',
        ),
      ],
    ),

    // ── 2. SPIT ID Card — pending verification ─────────────────────────
    FoundItem(
      id: 'found002',
      title: 'SPIT College ID Card',
      description:
          'Found a SPIT student ID card near the main entrance notice '
          'board. The card has a photo and a roll number. '
          'Handing it to anyone — please contact me to collect.',
      category: 'Documents',
      location: 'Main Entrance',
      date: DateTime.now().subtract(const Duration(hours: 5)),
      reporterName: 'Dev Kulkarni',
      reporterAvatar: 'DK',
      status: 'unclaimed',
      contactEmail: 'dev.kulkarni@spit.ac.in',
      handoverLocation: 'Admin Block — Help Desk',
      reporterRole: UserRole.staff,
      reporterId: 'stf_dk_002',
      verificationQuestion: 'What is the department written on the ID card?',
      verificationAnswer: 'information technology',
      claimStatus: ClaimStatus.pendingVerification,
      claimantId: 'stu_sv_004',
      claimantName: 'Sahil Verma',
      isIdentityRevealed: false,
      auditTrail: [
        AuditLogEntry(
          id: 'al_f002_1',
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          action: AuditAction.posted,
          actorId: 'stf_dk_002',
          actorName: 'Dev Kulkarni',
          actorRole: UserRole.staff,
          note: 'Found item reported near main entrance',
        ),
        AuditLogEntry(
          id: 'al_f002_2',
          timestamp: DateTime.now().subtract(
            const Duration(hours: 1, minutes: 30),
          ),
          action: AuditAction.claimAttempted,
          actorId: 'stu_sv_004',
          actorName: 'Anonymous Claimer',
          actorRole: UserRole.student,
          note: 'Claim submitted with verification answer',
        ),
      ],
    ),

    // ── 3. Blue Hydro Flask — handed over (matched to lost006) ──────────
    FoundItem(
      id: 'found003',
      title: 'Blue Hydro Flask Bottle (750ml)',
      description:
          'Found a blue Hydro Flask near the sports ground bleachers '
          'after the cricket match. Has stickers on it and initials '
          'scratched near the base.',
      category: 'Accessories',
      location: 'Sports Ground',
      date: DateTime.now().subtract(const Duration(days: 3)),
      reporterName: 'Neha Joshi',
      reporterAvatar: 'NJ',
      status: 'claimed',
      contactEmail: 'neha.joshi@spit.ac.in',
      reporterRole: UserRole.student,
      reporterId: 'stu_nj_003',
      claimStatus: ClaimStatus.handedOver,
      claimantId: 'stu_kp_010',
      claimantName: 'Krish Patel',
      isIdentityRevealed: true,
      handoverConfirmedAt: DateTime.now().subtract(
        const Duration(days: 1, hours: 18),
      ),
      auditTrail: [
        AuditLogEntry(
          id: 'al_f003_1',
          timestamp: DateTime.now().subtract(const Duration(days: 3)),
          action: AuditAction.posted,
          actorId: 'stu_nj_003',
          actorName: 'Neha Joshi',
          actorRole: UserRole.student,
          note: 'Found item reported at sports ground',
        ),
        AuditLogEntry(
          id: 'al_f003_2',
          timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 8)),
          action: AuditAction.claimAttempted,
          actorId: 'stu_kp_010',
          actorName: 'Krish Patel',
          actorRole: UserRole.student,
          note: 'Claim submitted — matched via TraceIt system',
        ),
        AuditLogEntry(
          id: 'al_f003_3',
          timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 7)),
          action: AuditAction.claimVerified,
          actorId: 'system',
          actorName: 'TraceIt System',
          actorRole: UserRole.system,
          note: 'Claim verified — chat unlocked for both parties',
        ),
        AuditLogEntry(
          id: 'al_f003_4',
          timestamp: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
          action: AuditAction.identityRevealed,
          actorId: 'stu_kp_010',
          actorName: 'Krish Patel',
          actorRole: UserRole.student,
          note: 'Both parties consented to identity reveal',
        ),
        AuditLogEntry(
          id: 'al_f003_5',
          timestamp: DateTime.now().subtract(
            const Duration(days: 1, hours: 18),
          ),
          action: AuditAction.handoverConfirmed,
          actorId: 'stu_nj_003',
          actorName: 'Neha Joshi',
          actorRole: UserRole.student,
          note:
              'Item physically returned to Krish Patel at library entrance 🎉',
        ),
      ],
    ),

    // ── 4. Green Engineering Notebook — handed over (matched to lost003) ─
    FoundItem(
      id: 'found004',
      title: 'Green Engineering Notebook (A4 Spiral)',
      description:
          'Found a green A4 spiral notebook in the workshop after the '
          'thermodynamics lab session. Name written on the first page.',
      category: 'Stationery',
      location: 'Workshop — Lab 3',
      date: DateTime.now().subtract(const Duration(days: 2)),
      reporterName: 'Aditya Patil',
      reporterAvatar: 'AP',
      status: 'claimed',
      reporterRole: UserRole.student,
      reporterId: 'stu_ap_006',
      claimStatus: ClaimStatus.handedOver,
      claimantId: 'stu_tt_011',
      claimantName: 'Tanvi Tiwari',
      isIdentityRevealed: true,
      handoverConfirmedAt: DateTime.now().subtract(const Duration(hours: 18)),
      auditTrail: [
        AuditLogEntry(
          id: 'al_f004_1',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          action: AuditAction.posted,
          actorId: 'stu_ap_006',
          actorName: 'Aditya Patil',
          actorRole: UserRole.student,
          note: 'Found item reported — workshop lab 3',
        ),
        AuditLogEntry(
          id: 'al_f004_2',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 8)),
          action: AuditAction.claimAttempted,
          actorId: 'stu_tt_011',
          actorName: 'Tanvi Tiwari',
          actorRole: UserRole.student,
          note: 'Claim submitted',
        ),
        AuditLogEntry(
          id: 'al_f004_3',
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 7)),
          action: AuditAction.claimVerified,
          actorId: 'system',
          actorName: 'TraceIt System',
          actorRole: UserRole.system,
          note: 'Claim verified — chat unlocked',
        ),
        AuditLogEntry(
          id: 'al_f004_4',
          timestamp: DateTime.now().subtract(const Duration(hours: 18)),
          action: AuditAction.handoverConfirmed,
          actorId: 'stu_ap_006',
          actorName: 'Aditya Patil',
          actorRole: UserRole.student,
          note: 'Notebook returned to Tanvi Tiwari 🎉',
        ),
      ],
    ),

    // ── 5. Silver Watch — verified, chat unlocked ──────────────────────
    FoundItem(
      id: 'found005',
      title: 'Silver Fossil Wristwatch',
      description:
          'Found a silver Fossil wristwatch on a bench outside the '
          'seminar hall. The watch has a metal bracelet and the name '
          '"RM" engraved on the back case.',
      category: 'Accessories',
      location: 'Seminar Hall — Bench',
      date: DateTime.now().subtract(const Duration(hours: 8)),
      reporterName: 'Prachi Mane',
      reporterAvatar: 'PM',
      status: 'unclaimed',
      contactEmail: 'prachi.mane@spit.ac.in',
      handoverLocation: 'Library — Help Desk',
      reporterRole: UserRole.student,
      reporterId: 'stu_pm_008',
      verificationQuestion: 'What are the initials engraved on the back?',
      verificationAnswer: 'RM',
      claimStatus: ClaimStatus.verified,
      claimantId: 'stu_rm_012',
      claimantName: 'Rohit Mehra',
      isIdentityRevealed: true,
      auditTrail: [
        AuditLogEntry(
          id: 'al_f005_1',
          timestamp: DateTime.now().subtract(const Duration(hours: 8)),
          action: AuditAction.posted,
          actorId: 'stu_pm_008',
          actorName: 'Prachi Mane',
          actorRole: UserRole.student,
          note: 'Found item reported — seminar hall bench',
        ),
        AuditLogEntry(
          id: 'al_f005_2',
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
          action: AuditAction.claimAttempted,
          actorId: 'stu_rm_012',
          actorName: 'Rohit Mehra',
          actorRole: UserRole.student,
          note: 'Claim with verification answer submitted',
        ),
        AuditLogEntry(
          id: 'al_f005_3',
          timestamp: DateTime.now().subtract(
            const Duration(hours: 4, minutes: 45),
          ),
          action: AuditAction.claimVerified,
          actorId: 'system',
          actorName: 'TraceIt System',
          actorRole: UserRole.system,
          note: 'Verification passed — chat now active',
        ),
        AuditLogEntry(
          id: 'al_f005_4',
          timestamp: DateTime.now().subtract(const Duration(hours: 4)),
          action: AuditAction.identityRevealed,
          actorId: 'stu_rm_012',
          actorName: 'Rohit Mehra',
          actorRole: UserRole.student,
          note: 'Both parties revealed identities — meeting arranged',
        ),
      ],
    ),

    // ── 6. Navy Blue Hoodie — unclaimed, no verification question ────────
    FoundItem(
      id: 'found006',
      title: 'Navy Blue SPIT Hoodie (Size L)',
      description:
          'Found a navy blue SPIT hoodie left on a bench outside the '
          'seminar hall entrance. It has "SPIT 2025" printed on the back. '
          'Name tag inside the collar.',
      category: 'Clothing',
      location: 'Seminar Hall — Entrance',
      date: DateTime.now().subtract(const Duration(days: 1, hours: 12)),
      reporterName: 'Siddharth Nair',
      reporterAvatar: 'SN',
      status: 'unclaimed',
      contactEmail: 'siddharth.nair@spit.ac.in',
      handoverLocation: 'Student Council Room — First Floor',
      reporterRole: UserRole.student,
      reporterId: 'stu_sn_009',
      claimStatus: ClaimStatus.unclaimed,
      auditTrail: [
        AuditLogEntry(
          id: 'al_f006_1',
          timestamp: DateTime.now().subtract(
            const Duration(days: 1, hours: 12),
          ),
          action: AuditAction.posted,
          actorId: 'stu_sn_009',
          actorName: 'Siddharth Nair',
          actorRole: UserRole.student,
          note: 'Found item reported — seminar hall entrance',
        ),
      ],
    ),

    // ── 7. Casio Calculator — pending verification (matched to lost002) ──
    FoundItem(
      id: 'found_calc_007',
      title: 'Black Casio Scientific Calculator',
      description:
          'Found a black Casio FX-991ES Plus calculator in Classroom '
          '3B after the maths lecture. Has a cracked solar panel cover '
          'and writing on the back.',
      category: 'Electronics',
      location: 'Classroom Block — Room 3B',
      date: DateTime.now().subtract(const Duration(days: 1)),
      reporterName: 'Harsh Gupta',
      reporterAvatar: 'HG',
      status: 'unclaimed',
      contactEmail: 'harsh.gupta@spit.ac.in',
      reporterRole: UserRole.student,
      reporterId: 'stu_hg_005',
      verificationQuestion: 'What is written on the back of the calculator?',
      verificationAnswer: '2023ce045',
      claimStatus: ClaimStatus.pendingVerification,
      claimantId: 'stu_pn_002',
      claimantName: 'Priya Nambiar',
      isIdentityRevealed: false,
      auditTrail: [
        AuditLogEntry(
          id: 'al_f007_1',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          action: AuditAction.posted,
          actorId: 'stu_hg_005',
          actorName: 'Harsh Gupta',
          actorRole: UserRole.student,
          note: 'Found item reported — classroom 3B',
        ),
        AuditLogEntry(
          id: 'al_f007_2',
          timestamp: DateTime.now().subtract(
            const Duration(hours: 5, minutes: 30),
          ),
          action: AuditAction.claimAttempted,
          actorId: 'stu_pn_002',
          actorName: 'Anonymous Claimer',
          actorRole: UserRole.student,
          note:
              'Claim submitted with verification answer — system matching in progress',
        ),
      ],
    ),
  ];
}
