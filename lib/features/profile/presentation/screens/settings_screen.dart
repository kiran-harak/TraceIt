import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';

// ─── Theme Mode Enum ──────────────────────────────────────────────────────────

enum _ThemeChoice { system, light, dark }

// ─── Screen ───────────────────────────────────────────────────────────────────

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {

  // ── Notification prefs ────────────────────────────────────────────────────
  bool _notifMatches   = true;
  bool _notifResponses = true;
  bool _notifReminders = true;
  bool _notifSystem    = false;

  // ── Appearance ────────────────────────────────────────────────────────────
  _ThemeChoice _themeChoice = _ThemeChoice.system;

  // ── Privacy ───────────────────────────────────────────────────────────────
  bool _showContact  = true;
  bool _anonymousMode = false;

  // ── Entry animation ───────────────────────────────────────────────────────
  late final AnimationController _entryCtrl;
  late final Animation<double>   _fadeAnim;
  late final Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnim  = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    WidgetsBinding.instance.addPostFrameCallback((_) => _entryCtrl.forward());
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _showComingSoon(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label — ${AppStrings.comingSoon}',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmDeleteAccount() async {
    HapticFeedback.mediumImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor:
              isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Text('Delete Account?',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          content: Text(
            'All your posts, reports, and personal data will be permanently deleted. This cannot be undone.',
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.65),
              height: 1.55,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Delete Account'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      _showComingSoon('Delete Account');
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
                AppSizes.pageHorizontalPadding,
                AppSizes.lg,
                AppSizes.pageHorizontalPadding,
                AppSizes.scrollBottomPadding),
            children: [

              // ── Notifications ──────────────────────────────────────────
              _Section(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                iconColor: AppColors.primary,
                isDark: isDark,
                children: [
                  _ToggleTile(
                    icon: Icons.auto_awesome_rounded,
                    iconColor: AppColors.warning,
                    label: 'Match Alerts',
                    subtitle: 'When a found item may match your lost report',
                    value: _notifMatches,
                    isDark: isDark,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _notifMatches = v);
                    },
                  ),
                  _Divider(isDark: isDark),
                  _ToggleTile(
                    icon: Icons.chat_bubble_outline_rounded,
                    iconColor: AppColors.primary,
                    label: 'Responses',
                    subtitle: 'When someone replies to your post',
                    value: _notifResponses,
                    isDark: isDark,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _notifResponses = v);
                    },
                  ),
                  _Divider(isDark: isDark),
                  _ToggleTile(
                    icon: Icons.notifications_active_rounded,
                    iconColor: AppColors.lostColor,
                    label: 'Reminders',
                    subtitle: 'Nudges for posts still active after 7 days',
                    value: _notifReminders,
                    isDark: isDark,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _notifReminders = v);
                    },
                  ),
                  _Divider(isDark: isDark),
                  _ToggleTile(
                    icon: Icons.info_outline_rounded,
                    iconColor: AppColors.textTertiary,
                    label: 'System Updates',
                    subtitle: 'Announcements and app news',
                    value: _notifSystem,
                    isDark: isDark,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _notifSystem = v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.xl2),

              // ── Appearance ─────────────────────────────────────────────
              _Section(
                icon: Icons.palette_outlined,
                title: 'Appearance',
                iconColor: AppColors.resolvedColor,
                isDark: isDark,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _ThemeSelector(
                          selected: _themeChoice,
                          isDark: isDark,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _themeChoice = v);
                            // Phase 2: apply via ThemeBloc/Provider
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.xl2),

              // ── Privacy ────────────────────────────────────────────────
              _Section(
                icon: Icons.lock_outline_rounded,
                title: 'Privacy',
                iconColor: AppColors.foundColor,
                isDark: isDark,
                children: [
                  _ToggleTile(
                    icon: Icons.contact_phone_outlined,
                    iconColor: AppColors.primary,
                    label: 'Show Contact Info',
                    subtitle: 'Allow other SPIT users to see your email',
                    value: _showContact,
                    isDark: isDark,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _showContact = v);
                    },
                  ),
                  _Divider(isDark: isDark),
                  _ToggleTile(
                    icon: Icons.person_off_outlined,
                    iconColor: AppColors.warning,
                    label: 'Anonymous Mode',
                    subtitle: 'Hide your name on new posts (show "SPIT User")',
                    value: _anonymousMode,
                    isDark: isDark,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _anonymousMode = v);
                    },
                  ),
                  _Divider(isDark: isDark),
                  _TapTile(
                    icon: Icons.policy_outlined,
                    iconColor: AppColors.primary,
                    label: 'Privacy Policy',
                    isDark: isDark,
                    onTap: () => _showComingSoon('Privacy Policy'),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.xl2),

              // ── Account ────────────────────────────────────────────────
              _Section(
                icon: Icons.manage_accounts_outlined,
                title: 'Account',
                iconColor: AppColors.info,
                isDark: isDark,
                children: [
                  _TapTile(
                    icon: Icons.lock_reset_rounded,
                    iconColor: AppColors.primary,
                    label: 'Change Password',
                    isDark: isDark,
                    onTap: () => _showComingSoon('Change Password'),
                  ),
                  _Divider(isDark: isDark),
                  _TapTile(
                    icon: Icons.mark_email_read_outlined,
                    iconColor: AppColors.foundColor,
                    label: 'Verify Email',
                    trailingLabel: 'Verified',
                    trailingColor: AppColors.success,
                    isDark: isDark,
                    onTap: () => _showComingSoon('Verify Email'),
                  ),
                  _Divider(isDark: isDark),
                  _TapTile(
                    icon: Icons.delete_forever_rounded,
                    iconColor: AppColors.error,
                    label: 'Delete Account',
                    labelColor: AppColors.error,
                    isDark: isDark,
                    onTap: _confirmDeleteAccount,
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.xl2),

              // ── About ──────────────────────────────────────────────────
              _Section(
                icon: Icons.info_outline_rounded,
                title: 'About',
                iconColor: AppColors.textTertiary,
                isDark: isDark,
                children: [
                  _TapTile(
                    icon: Icons.help_outline_rounded,
                    iconColor: AppColors.primary,
                    label: 'Help & Support',
                    isDark: isDark,
                    onTap: () => _showComingSoon('Help & Support'),
                  ),
                  _Divider(isDark: isDark),
                  _TapTile(
                    icon: Icons.star_outline_rounded,
                    iconColor: AppColors.warning,
                    label: 'Rate the App',
                    isDark: isDark,
                    onTap: () => _showComingSoon('Rate the App'),
                  ),
                  _Divider(isDark: isDark),
                  _TapTile(
                    icon: Icons.code_rounded,
                    iconColor: AppColors.textTertiary,
                    label: 'App Version',
                    trailingLabel: AppStrings.appVersion,
                    isDark: isDark,
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Section Card ─────────────────────────────────────────────────────────────

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.isDark,
    required this.children,
  });

  final IconData icon;
  final String title;
  final Color iconColor;
  final bool isDark;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 14, color: iconColor),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                letterSpacing: 0.4,
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),
        // Card
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(AppSizes.radiusXl),
            border: Border.all(
              color: isDark
                  ? AppColors.borderDark.withOpacity(0.5)
                  : AppColors.borderLight.withOpacity(0.7),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.14 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

// ─── Toggle Tile ──────────────────────────────────────────────────────────────

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.isDark,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String subtitle;
  final bool value;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: AppSizes.iconBoxSm,
            height: AppSizes.iconBoxSm,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Switch.adaptive(
              key: ValueKey(value),
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tap Tile ─────────────────────────────────────────────────────────────────

class _TapTile extends StatelessWidget {
  const _TapTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.isDark,
    required this.onTap,
    this.trailingLabel,
    this.trailingColor,
    this.labelColor,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final bool isDark;
  final VoidCallback onTap;
  final String? trailingLabel;
  final Color? trailingColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(AppSizes.radiusXl),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: AppSizes.iconBoxSm,
              height: AppSizes.iconBoxSm,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: labelColor ??
                      (isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimary),
                ),
              ),
            ),
            if (trailingLabel != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (trailingColor ?? AppColors.textTertiary)
                      .withOpacity(0.11),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  trailingLabel!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color:
                        trailingColor ?? AppColors.textTertiary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Thin divider ─────────────────────────────────────────────────────────────

class _Divider extends StatelessWidget {
  const _Divider({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 56,
      color: isDark
          ? AppColors.dividerDark
          : AppColors.dividerLight,
    );
  }
}

// ─── Theme Selector ───────────────────────────────────────────────────────────

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector({
    required this.selected,
    required this.isDark,
    required this.onChanged,
  });

  final _ThemeChoice selected;
  final bool isDark;
  final ValueChanged<_ThemeChoice> onChanged;

  static const _options = [
    _ThemeChoice.system,
    _ThemeChoice.light,
    _ThemeChoice.dark,
  ];
  static const _labels = ['System', 'Light', 'Dark'];
  static const _icons  = [
    Icons.brightness_auto_rounded,
    Icons.light_mode_rounded,
    Icons.dark_mode_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: List.generate(_options.length, (i) {
          final isActive = selected == _options[i];
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(_options[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isActive
                      ? (isDark
                          ? AppColors.surfaceDark
                          : AppColors.surfaceLight)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(isDark ? 0.25 : 0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _icons[i],
                      size: 14,
                      color: isActive
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiary),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _labels[i],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isActive
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: isActive
                            ? AppColors.primary
                            : (isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}