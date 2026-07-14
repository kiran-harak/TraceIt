// lib/features/found_items/presentation/widgets/submit_to_authority_sheet.dart
//
// Bottom sheet for selecting a campus authority to submit a found item to.
// Phase 1: uses a hardcoded dummy authority list.
// Phase 2: replace DummyAuthorities.all with a Firestore query.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/user_role.dart';
import '../../../../core/models/audit_log_entry.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Authority Profile Model (Phase 1 dummy)
// ─────────────────────────────────────────────────────────────────────────────

class AuthorityProfile {
  const AuthorityProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    required this.initials,
    this.postLocation,
    this.contactNumber,
  });

  final String id;
  final String name;
  final UserRole role;
  final String department;
  final String initials;
  final String? postLocation;
  final String? contactNumber;
}

/// Dummy authority list. Phase 2: replace with Firestore stream.
abstract class DummyAuthorities {
  static const all = [
    AuthorityProfile(
      id: 'auth001',
      name: 'Dr. Priya Nair',
      role: UserRole.staff,
      department: 'Computer Engineering',
      initials: 'PN',
      contactNumber: 'Ext. 201',
    ),
    AuthorityProfile(
      id: 'auth002',
      name: 'Prof. Anand Kulkarni',
      role: UserRole.staff,
      department: 'Information Technology',
      initials: 'AK',
      contactNumber: 'Ext. 215',
    ),
    AuthorityProfile(
      id: 'auth003',
      name: 'Ms. Rekha Joshi',
      role: UserRole.admin,
      department: 'Administration Office',
      initials: 'RJ',
      contactNumber: 'Ext. 100',
    ),
    AuthorityProfile(
      id: 'auth004',
      name: 'Constable Santosh Patil',
      role: UserRole.securityGuard,
      department: 'Campus Security',
      initials: 'SP',
      postLocation: 'Main Gate',
    ),
    AuthorityProfile(
      id: 'auth005',
      name: 'Constable Vijay More',
      role: UserRole.securityGuard,
      department: 'Campus Security',
      initials: 'VM',
      postLocation: 'Library Block',
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Public helper
// ─────────────────────────────────────────────────────────────────────────────

Future<void> showSubmitToAuthoritySheet(
  BuildContext context, {
  required String submitterName,
  required void Function(
    AuthorityProfile authority,
    AuditLogEntry logEntry,
    String? note,
  )
  onSubmitted,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => SubmitToAuthoritySheet(
      submitterName: submitterName,
      onSubmitted: onSubmitted,
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Sheet Widget
// ─────────────────────────────────────────────────────────────────────────────

class SubmitToAuthoritySheet extends StatefulWidget {
  const SubmitToAuthoritySheet({
    super.key,
    required this.submitterName,
    required this.onSubmitted,
  });

  final String submitterName;
  final void Function(
    AuthorityProfile authority,
    AuditLogEntry logEntry,
    String? note,
  )
  onSubmitted;

  @override
  State<SubmitToAuthoritySheet> createState() => _SubmitToAuthoritySheetState();
}

class _SubmitToAuthoritySheetState extends State<SubmitToAuthoritySheet> {
  AuthorityProfile? _selected;
  final _noteCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_selected == null) return;
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));

    final log = AuditLogFactory.submittedToAuthority(
      actorId: 'local_${DateTime.now().millisecondsSinceEpoch}',
      actorName: widget.submitterName,
      actorRole: UserRole.student,
      fromHolder: widget.submitterName,
      toHolder: _selected!.name,
      note: _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
    );

    if (mounted) {
      Navigator.of(context).pop();
      widget.onSubmitted(
        _selected!,
        log,
        _noteCtrl.text.trim().isNotEmpty ? _noteCtrl.text.trim() : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 4),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.softBorder(isDark),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.teal.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.send_rounded,
                        color: AppColors.teal,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Submit to Authority',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(isDark ? 0.10 : 0.07),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.info.withOpacity(0.20)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: AppColors.info,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'The selected authority will be notified and can '
                          'physically accept this item. A full audit trail '
                          'will be created for every handover step.',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMid(isDark),
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Select Authority',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMid(isDark),
                  ),
                ),
              ],
            ),
          ),

          // Authority list
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              itemCount: DummyAuthorities.all.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final auth = DummyAuthorities.all[i];
                final isSelected = _selected?.id == auth.id;
                return _AuthorityTile(
                  authority: auth,
                  isSelected: isSelected,
                  isDark: isDark,
                  theme: theme,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selected = auth);
                  },
                );
              },
            ),
          ),

          // Note + Confirm
          Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 24 + bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Note (optional)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMid(isDark),
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  style: TextStyle(
                    color: AppColors.textHigh(isDark),
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g. Found near the library entrance at 3 PM',
                    hintStyle: TextStyle(
                      color: AppColors.textLow(isDark),
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: isDark
                        ? AppColors.surface2Dark
                        : AppColors.surface2Light,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      borderSide: BorderSide(
                        color: AppColors.softBorder(isDark),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      borderSide: BorderSide(
                        color: AppColors.softBorder(isDark),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: (_selected == null || _isLoading)
                        ? null
                        : _confirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.teal.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.send_rounded, size: 17),
                              const SizedBox(width: 8),
                              Text(
                                _selected == null
                                    ? 'Select an authority'
                                    : 'Submit to ${_selected!.name.split(' ').last}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Authority Tile
// ─────────────────────────────────────────────────────────────────────────────

class _AuthorityTile extends StatelessWidget {
  const _AuthorityTile({
    required this.authority,
    required this.isSelected,
    required this.isDark,
    required this.theme,
    required this.onTap,
  });

  final AuthorityProfile authority;
  final bool isSelected;
  final bool isDark;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final roleColor = authority.role.color;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? roleColor.withOpacity(isDark ? 0.12 : 0.07)
              : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: isSelected
                ? roleColor.withOpacity(0.5)
                : AppColors.softBorder(isDark),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: roleColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                authority.initials,
                style: TextStyle(
                  color: roleColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    authority.name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textHigh(isDark),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: roleColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          authority.role.badgeLabel,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: roleColor,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          authority.postLocation ?? authority.department,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textLow(isDark),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (authority.contactNumber != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      authority.contactNumber!,
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textLow(isDark),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Radio
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? roleColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? roleColor : AppColors.softBorder(isDark),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
