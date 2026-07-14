
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/services/user_session.dart';
import '../../../posts/presentation/screens/my_posts_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─── Screen ───────────────────────────────────────────────────────────────────

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({
    super.key,
    required this.currentTheme,
    required this.onThemeChanged,
  });

  final ThemeMode currentTheme;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen>
    with SingleTickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────────────────
  late ThemeMode _themeMode;
  bool _pushEnabled = true;
  bool _matchAlertsEnabled = true;
  bool _weeklyDigestEnabled = false;

  // ── Entry animation ────────────────────────────────────────────────────────
  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  static const String _appVersion = '1.0.0';
  static const String _buildNumber = '12';

  @override
  void initState() {
    super.initState();
    _themeMode = widget.currentTheme;
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void _changeTheme(ThemeMode mode) {
    HapticFeedback.selectionClick();
    setState(() => _themeMode = mode);
    widget.onThemeChanged(mode);
  }

  void _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        title: const Text('Sign out?'),
        content: const Text(
            'You will be taken back to the login screen. Your data will be preserved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await Supabase.instance.client.auth.signOut();
      UserSession.instance.clear();
      _showSnack('Signed out successfully', isError: false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: isError ? AppColors.error : AppColors.success,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ));
  }

  void _showPhase2Snack(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$feature coming in Phase 2!'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.primary,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      duration: const Duration(seconds: 2),
    ));
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
              height: 1,
              color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
                16, 16, 16, AppSizes.scrollBottomPadding),
            children: [
              // ── Appearance ───────────────────────────
              _SectionHeader(label: 'Appearance', isDark: isDark),
              _SettingsCard(
                isDark: isDark,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Theme',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('Controls the app\'s colour scheme',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withOpacity(0.45),
                            )),
                        const SizedBox(height: 14),
                        _ThemeSegment(
                          current: _themeMode,
                          isDark: isDark,
                          onChanged: _changeTheme,
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // ── Notifications ─────────────────────────
              _SectionHeader(label: 'Notifications', isDark: isDark),
              _SettingsCard(
                isDark: isDark,
                children: [
                  _ToggleTile(
                    icon: Icons.notifications_outlined,
                    iconColor: AppColors.primary,
                    title: 'Push Notifications',
                    subtitle: 'Receive alerts on your device',
                    value: _pushEnabled,
                    isDark: isDark,
                    theme: theme,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _pushEnabled = v);
                    },
                    isFirst: true,
                  ),
                  _Divider(isDark: isDark),
                  _ToggleTile(
                    icon: Icons.search_rounded,
                    iconColor: AppColors.lostColor,
                    title: 'Match Alerts',
                    subtitle: 'Notify when a matching item is found',
                    value: _matchAlertsEnabled,
                    isDark: isDark,
                    theme: theme,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _matchAlertsEnabled = v);
                    },
                  ),
                  _Divider(isDark: isDark),
                  _ToggleTile(
                    icon: Icons.email_outlined,
                    iconColor: AppColors.foundColor,
                    title: 'Weekly Digest',
                    subtitle: 'Get a weekly summary via email',
                    value: _weeklyDigestEnabled,
                    isDark: isDark,
                    theme: theme,
                    onChanged: (v) {
                      HapticFeedback.selectionClick();
                      setState(() => _weeklyDigestEnabled = v);
                    },
                    isLast: true,
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // ── Account ───────────────────────────────
              _SectionHeader(label: 'Account', isDark: isDark),
              _SettingsCard(
                isDark: isDark,
                children: [
                  _NavTile(
                    icon: Icons.person_outline_rounded,
                    iconColor: AppColors.primary,
                    title: 'Edit Profile',
                    subtitle: 'Name, avatar, department',
                    isDark: isDark,
                    theme: theme,
                    isFirst: true,
                    onTap: () => _showPhase2Snack('Edit Profile'),
                  ),
                  _Divider(isDark: isDark),
                  _NavTile(
                    icon: Icons.inventory_2_outlined,
                    iconColor: AppColors.lostColor,
                    title: 'My Posts',
                    subtitle: 'View your active and resolved posts',
                    isDark: isDark,
                    theme: theme,
                    onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) => const MyPostsScreen(),
                        transitionsBuilder: (_, anim, __, child) =>
                            SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                              parent: anim,
                              curve: Curves.easeOutCubic)),
                          child: child,
                        ),
                        transitionDuration:
                            const Duration(milliseconds: 300),
                      ),
                    ),
                  ),
                  _Divider(isDark: isDark),
                  _NavTile(
                    icon: Icons.lock_outline_rounded,
                    iconColor: AppColors.textTertiary,
                    title: 'Change Password',
                    subtitle: 'Update your login credentials',
                    isDark: isDark,
                    theme: theme,
                    onTap: () => _showPhase2Snack('Change Password'),
                  ),
                  _Divider(isDark: isDark),
                  _NavTile(
                    icon: Icons.logout_rounded,
                    iconColor: AppColors.error,
                    title: 'Sign Out',
                    subtitle: 'Log out of your SPIT account',
                    isDark: isDark,
                    theme: theme,
                    isLast: true,
                    titleColor: AppColors.error,
                    showChevron: false,
                    onTap: _signOut,
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // ── About ─────────────────────────────────
              _SectionHeader(label: 'About', isDark: isDark),
              _SettingsCard(
                isDark: isDark,
                children: [
                  _NavTile(
                    icon: Icons.star_border_rounded,
                    iconColor: AppColors.gold,
                    title: 'Rate TraceIt',
                    subtitle: 'Enjoying the app? Leave a review!',
                    isDark: isDark,
                    theme: theme,
                    isFirst: true,
                    onTap: () => _showPhase2Snack('Rating'),
                  ),
                  _Divider(isDark: isDark),
                  _NavTile(
                    icon: Icons.privacy_tip_outlined,
                    iconColor: AppColors.primary,
                    title: 'Privacy Policy',
                    subtitle: 'How we use and protect your data',
                    isDark: isDark,
                    theme: theme,
                    onTap: () => _showPhase2Snack('Privacy Policy'),
                  ),
                  _Divider(isDark: isDark),
                  _NavTile(
                    icon: Icons.help_outline_rounded,
                    iconColor: AppColors.foundColor,
                    title: 'Help & Support',
                    subtitle: 'FAQs and contact options',
                    isDark: isDark,
                    theme: theme,
                    onTap: () => _showPhase2Snack('Help & Support'),
                  ),
                  _Divider(isDark: isDark),
                  // Version info tile (no nav)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.surface2Dark
                                : AppColors.surface2Light,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                          ),
                          child: Icon(Icons.info_outline_rounded,
                              size: 18,
                              color: isDark
                                  ? AppColors.textTertiaryDark
                                  : AppColors.textTertiary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Version',
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                '$_appVersion (Build $_buildNumber)',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.45),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.10),
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusFull),
                          ),
                          child: Text('Up to date',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              )),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // ── Footer ────────────────────────────────
              Center(
                child: Column(
                  children: [
                    // Logo mark
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.10),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: const Icon(Icons.travel_explore_rounded,
                          color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(height: 10),
                    Text('TraceIt',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        )),
                    const SizedBox(height: 4),
                    Text('Lost & Found for SPIT Campus',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.38),
                        )),
                    const SizedBox(height: 8),
                    Text('Made with ♥ at SPIT, Mumbai',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.28),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── 3-way theme segment switcher ────────────────────────────────────────────

class _ThemeSegment extends StatelessWidget {
  const _ThemeSegment({
    required this.current,
    required this.isDark,
    required this.onChanged,
  });

  final ThemeMode current;
  final bool isDark;
  final ValueChanged<ThemeMode> onChanged;

  static const _options = [
    (mode: ThemeMode.light, label: 'Light', icon: Icons.wb_sunny_rounded),
    (mode: ThemeMode.system, label: 'System', icon: Icons.brightness_auto_rounded),
    (mode: ThemeMode.dark, label: 'Dark', icon: Icons.nightlight_round),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(
          color: isDark
              ? AppColors.borderDark.withOpacity(0.5)
              : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: _options.indexed.map((entry) {
          final i = entry.$1;
          final opt = entry.$2;
          final isSelected = current == opt.mode;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(opt.mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : Colors.transparent,
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusSm),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.30),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      opt.icon,
                      size: 13,
                      color: isSelected
                          ? Colors.white
                          : isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      opt.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Reusable widgets ─────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, required this.isDark});
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiary,
          ),
        ),
      );
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.isDark, required this.children});
  final bool isDark;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: isDark
                ? AppColors.borderDark.withOpacity(0.5)
                : AppColors.borderLight.withOpacity(0.7),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.10 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      );
}

class _Divider extends StatelessWidget {
  const _Divider({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) => Divider(
        height: 1,
        indent: 64,
        endIndent: 0,
        color: isDark
            ? AppColors.dividerDark
            : AppColors.dividerLight,
      );
}

class _NavTile extends StatefulWidget {
  const _NavTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isDark,
    required this.theme,
    required this.onTap,
    this.isFirst = false,
    this.isLast = false,
    this.titleColor,
    this.showChevron = true,
  });

  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final bool isDark, isFirst, isLast, showChevron;
  final ThemeData theme;
  final VoidCallback onTap;
  final Color? titleColor;

  @override
  State<_NavTile> createState() => _NavTileState();
}

class _NavTileState extends State<_NavTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = _pressed
        ? (widget.isDark
            ? AppColors.surface2Dark
            : AppColors.surface2Light)
        : Colors.transparent;

    return GestureDetector(
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        setState(() => _pressed = true);
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        color: bgColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.iconColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Icon(widget.icon,
                  size: 18, color: widget.iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title,
                      style: widget.theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: widget.titleColor,
                      )),
                  const SizedBox(height: 2),
                  Text(widget.subtitle,
                      style: widget.theme.textTheme.bodySmall?.copyWith(
                        color: widget.theme.colorScheme.onSurface
                            .withOpacity(0.45),
                      )),
                ],
              ),
            ),
            if (widget.showChevron)
              Icon(Icons.chevron_right_rounded,
                  size: 18,
                  color: widget.isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.isDark,
    required this.theme,
    required this.onChanged,
    this.isFirst = false,
    this.isLast = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title, subtitle;
  final bool value, isDark, isFirst, isLast;
  final ThemeData theme;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.45),
                      )),
                ],
              ),
            ),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary,
            ),
          ],
        ),
      );
}