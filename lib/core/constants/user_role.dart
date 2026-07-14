import 'package:flutter/material.dart';
import 'app_colors.dart';

// ─────────────────────────────────────────────────────────────────────────────
// UserRole enum
//
// IMPORTANT: `fromKey` is a STATIC method and must live INSIDE the enum body
// (enhanced-enum syntax, Dart 2.17+).  Static members are NOT allowed inside
// Dart extensions, so it cannot be placed in UserRoleExtension.
// ─────────────────────────────────────────────────────────────────────────────
enum UserRole {
  student,
  staff,
  admin,
  securityGuard,
  system;

  /// Deserialise from the string [key] stored in Firestore / JSON.
  /// Throws [ArgumentError] for unknown keys.
  static UserRole fromKey(String key) {
    switch (key) {
      case 'student':       return UserRole.student;
      case 'staff':         return UserRole.staff;
      case 'admin':         return UserRole.admin;
      case 'securityGuard': return UserRole.securityGuard;
      case 'system':        return UserRole.system;
      default: throw ArgumentError('Unknown UserRole key: "$key"');
    }
  }
}

// ── Instance helpers ──────────────────────────────────────────────────────────
extension UserRoleExtension on UserRole {
  /// Serialisation key – matches the string stored in Firestore.
  String get key {
    switch (this) {
      case UserRole.student:       return 'student';
      case UserRole.staff:         return 'staff';
      case UserRole.admin:         return 'admin';
      case UserRole.securityGuard: return 'securityGuard';
      case UserRole.system:        return 'system';
    }
  }

  String get displayName {
    switch (this) {
      case UserRole.student:       return 'Student';
      case UserRole.staff:         return 'Staff';
      case UserRole.admin:         return 'Admin';
      case UserRole.securityGuard: return 'Security Guard';
      case UserRole.system:        return 'System';
    }
  }

  String get shortCode {
    switch (this) {
      case UserRole.student:       return 'STU';
      case UserRole.staff:         return 'STF';
      case UserRole.admin:         return 'ADM';
      case UserRole.securityGuard: return 'SEC';
      case UserRole.system:        return 'SYS';
    }
  }

  String get badgeLabel {
    switch (this) {
      case UserRole.student:       return 'Student';
      case UserRole.staff:         return 'Faculty';
      case UserRole.admin:         return 'Admin';
      case UserRole.securityGuard: return 'Security';
      case UserRole.system:        return 'System';
    }
  }

  IconData get icon {
    switch (this) {
      case UserRole.student:       return Icons.school_rounded;
      case UserRole.staff:         return Icons.badge_rounded;
      case UserRole.admin:         return Icons.admin_panel_settings_rounded;
      case UserRole.securityGuard: return Icons.security_rounded;
      case UserRole.system:        return Icons.settings_rounded;
    }
  }

  Color get color {
    switch (this) {
      case UserRole.student:       return AppColors.primary;
      case UserRole.staff:         return AppColors.teal;
      case UserRole.admin:         return AppColors.resolvedColor;
      case UserRole.securityGuard: return AppColors.warning;
      case UserRole.system:        return AppColors.primary;
    }
  }

  Color get subtleColor => color.withOpacity(0.12);

  /// `true` for Staff, Admin, SecurityGuard – anyone who can accept/manage
  /// item submissions.
  bool get isAuthority =>
      this == UserRole.staff ||
      this == UserRole.admin ||
      this == UserRole.securityGuard;

  /// Profile fields visible for this role on the registration / edit screen.
  List<ProfileField> get profileFields {
    const base = [
      ProfileField.fullName,
      ProfileField.email,
      ProfileField.phone,
      ProfileField.photo,
      ProfileField.department,
    ];
    switch (this) {
      case UserRole.student:
        return [...base, ProfileField.rollNumber, ProfileField.year];
      case UserRole.staff:
        return [...base, ProfileField.staffId, ProfileField.designation];
      case UserRole.admin:
        return [
          ...base,
          ProfileField.staffId,
          ProfileField.designation,
          ProfileField.adminCode,
        ];
      case UserRole.securityGuard:
        return [
          ProfileField.fullName,
          ProfileField.email,
          ProfileField.phone,
          ProfileField.photo,
          ProfileField.guardId,
          ProfileField.postLocation,
        ];
      case UserRole.system:
        return base;
    }
  }
}

// ── Profile Fields ────────────────────────────────────────────────────────────
enum ProfileField {
  fullName,
  email,
  phone,
  photo,
  department,
  rollNumber,
  year,
  staffId,
  designation,
  adminCode,
  guardId,
  postLocation,
}

extension ProfileFieldExtension on ProfileField {
  String get label {
    switch (this) {
      case ProfileField.fullName:     return 'Full Name';
      case ProfileField.email:        return 'Email';
      case ProfileField.phone:        return 'Contact Number';
      case ProfileField.photo:        return 'Profile Photo';
      case ProfileField.department:   return 'Department';
      case ProfileField.rollNumber:   return 'Roll Number';
      case ProfileField.year:         return 'Year of Study';
      case ProfileField.staffId:      return 'Staff ID';
      case ProfileField.designation:  return 'Designation';
      case ProfileField.adminCode:    return 'Admin Code';
      case ProfileField.guardId:      return 'Guard ID';
      case ProfileField.postLocation: return 'Post Station';
    }
  }

  IconData get icon {
    switch (this) {
      case ProfileField.fullName:     return Icons.person_outline_rounded;
      case ProfileField.email:        return Icons.email_outlined;
      case ProfileField.phone:        return Icons.phone_outlined;
      case ProfileField.photo:        return Icons.camera_alt_outlined;
      case ProfileField.department:   return Icons.business_outlined;
      case ProfileField.rollNumber:   return Icons.tag_rounded;
      case ProfileField.year:         return Icons.calendar_today_outlined;
      case ProfileField.staffId:      return Icons.badge_outlined;
      case ProfileField.designation:  return Icons.work_outline_rounded;
      case ProfileField.adminCode:    return Icons.lock_outline_rounded;
      case ProfileField.guardId:      return Icons.shield_outlined;
      case ProfileField.postLocation: return Icons.location_on_outlined;
    }
  }
}

// ── Role Permissions ──────────────────────────────────────────────────────────
/// Central permissions registry.  Call `RolePermissions.canXxx(role)` to gate
/// any feature.  Phase 2 – replace with Firebase custom claims checks.
abstract class RolePermissions {
  RolePermissions._();

  // Posting ──────────────────────────────────────────────────────────────────
  static bool canPostLostItem(UserRole role)  => true;
  static bool canPostFoundItem(UserRole role) => true;
  static bool canEditOwnPost(UserRole role)   => true;
  static bool canDeleteOwnPost(UserRole role) => true;
  static bool canDeleteAnyPost(UserRole role) => role == UserRole.admin;

  // Authority flow ───────────────────────────────────────────────────────────
  /// Any user can submit a found item to campus authority.
  static bool canSubmitToAuthority(UserRole role) => true;
  /// Only authority roles can accept/reject submitted items.
  static bool canAcceptSubmission(UserRole role) => role.isAuthority;
  static bool canRejectSubmission(UserRole role) => role.isAuthority;

  // Claim flow ───────────────────────────────────────────────────────────────
  static bool canAttemptClaim(UserRole role)             => true;
  /// Admin can override and skip the verification question.
  static bool canSkipVerificationQuestion(UserRole role) => role == UserRole.admin;

  // Identity / chat ──────────────────────────────────────────────────────────
  /// Authority always sees real identities in chat.
  static bool canSeeRealIdentityInChat(UserRole role) => role.isAuthority;
  /// Only the verified claimant or authority can confirm final handover.
  static bool canConfirmHandover(UserRole role) =>
      role.isAuthority || role == UserRole.student;

  // Audit trail ──────────────────────────────────────────────────────────────
  static bool canViewOwnAuditTrail(UserRole role)  => true;
  static bool canViewAllAuditTrails(UserRole role) => role.isAuthority;

  // Admin-only ───────────────────────────────────────────────────────────────
  static bool canManageUsers(UserRole role)           => role == UserRole.admin;
  static bool canViewStatistics(UserRole role)        => role.isAuthority;
  static bool canBroadcastNotification(UserRole role) =>
      role == UserRole.admin || role == UserRole.staff;

  // Chat ─────────────────────────────────────────────────────────────────────
  /// Authority can always initiate a chat on any item.
  static bool canInitiateChat(UserRole role) => role.isAuthority;

  /// Human-readable list of capabilities for a given role.
  /// Used on the Profile / Role Info screen.
  static List<String> getCapabilities(UserRole role) {
    final caps = <String>[
      'Post lost & found items',
      'View all campus posts',
      'Search & filter items',
      'Report items to authority',
    ];
    if (canAcceptSubmission(role))         caps.add('Accept / reject item submissions');
    if (canViewAllAuditTrails(role))       caps.add('View full audit trail for any item');
    else                                   caps.add('View audit trail for your own items');
    if (canDeleteAnyPost(role))            caps.add('Delete any post (admin)');
    if (canManageUsers(role))              caps.add('Manage users & assign roles');
    if (canSkipVerificationQuestion(role)) caps.add('Override / skip verification questions');
    if (canSeeRealIdentityInChat(role))    caps.add('See real identities in all chats');
    if (canBroadcastNotification(role))    caps.add('Broadcast campus-wide notifications');
    if (canViewStatistics(role))           caps.add('Access analytics & statistics dashboard');
    return caps;
  }
}