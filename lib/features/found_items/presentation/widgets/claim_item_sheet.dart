
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../domain/found_item_model.dart';

// ─── Contact method ───────────────────────────────────────────────────────────

enum _ContactMethod { whatsapp, email, phone }

extension _ContactMethodX on _ContactMethod {
  String get label =>
      const {
        _ContactMethod.whatsapp: 'WhatsApp',
        _ContactMethod.email: 'Email',
        _ContactMethod.phone: 'Phone',
      }[this]!;

  IconData get icon =>
      const {
        _ContactMethod.whatsapp: Icons.chat_rounded,
        _ContactMethod.email: Icons.email_outlined,
        _ContactMethod.phone: Icons.call_rounded,
      }[this]!;

  TextInputType get keyboard =>
      const {
        _ContactMethod.whatsapp: TextInputType.phone,
        _ContactMethod.email: TextInputType.emailAddress,
        _ContactMethod.phone: TextInputType.phone,
      }[this]!;

  String get hint =>
      const {
        _ContactMethod.whatsapp: 'Your WhatsApp number (10 digits)',
        _ContactMethod.email: 'Your email address',
        _ContactMethod.phone: 'Your phone number',
      }[this]!;
}

// ─── Sheet ────────────────────────────────────────────────────────────────────

class ClaimItemSheet extends StatefulWidget {
  const ClaimItemSheet({super.key, required this.item});

  final FoundItem item;

  static Future<void> show(BuildContext context, {required FoundItem item}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      builder: (_) => ClaimItemSheet(item: item),
    );
  }

  @override
  State<ClaimItemSheet> createState() => _ClaimItemSheetState();
}

class _ClaimItemSheetState extends State<ClaimItemSheet>
    with TickerProviderStateMixin {
  // ── Controllers ────────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _proofCtrl = TextEditingController();
  final _featuresCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  // ── State ──────────────────────────────────────────────────────────────────
  _ContactMethod _contactMethod = _ContactMethod.whatsapp;
  bool _isLoading = false;
  bool _isSuccess = false;

  // ── Animations ─────────────────────────────────────────────────────────────
  late final AnimationController _entryCtrl;
  late final Animation<double> _entryFade;
  late final Animation<Offset> _entrySlide;

  late final AnimationController _successCtrl;
  late final Animation<double> _successScale;
  late final Animation<double> _successFade;

  // For confetti dots
  late final AnimationController _confettiCtrl;
  final List<_ConfettiParticle> _confetti = [];

  bool get _isDirty =>
      _proofCtrl.text.isNotEmpty ||
      _featuresCtrl.text.isNotEmpty ||
      _contactCtrl.text.isNotEmpty;

  @override
  void initState() {
    super.initState();

    // Entry
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _entryFade =
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _entrySlide = Tween<Offset>(
      begin: const Offset(0, 0.07),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _entryCtrl.forward();

    // Success ring
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));
    _successScale = Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut));
    _successFade = CurvedAnimation(parent: _successCtrl, curve: Curves.easeOut);

    // Confetti
    _confettiCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));

    // Build confetti particles
    final rng = _SimplePrng(seed: 42);
    for (int i = 0; i < 18; i++) {
      _confetti.add(_ConfettiParticle(
        startX: 0.3 + rng.nextDouble() * 0.4,
        startY: 0.35,
        vx: (rng.nextDouble() - 0.5) * 2.4,
        vy: -(rng.nextDouble() * 1.8 + 0.6),
        color: _confettiColors[i % _confettiColors.length],
        size: rng.nextDouble() * 6 + 4,
        rotation: rng.nextDouble() * 6.28,
      ));
    }
  }

  static const _confettiColors = [
    AppColors.foundColor,
    AppColors.primary,
    AppColors.warning,
    AppColors.resolvedColor,
    AppColors.lostColor,
  ];

  @override
  void dispose() {
    _entryCtrl.dispose();
    _successCtrl.dispose();
    _confettiCtrl.dispose();
    _proofCtrl.dispose();
    _featuresCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    // Phase 2: POST to Firestore, send notification to reporter
    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isSuccess = true;
    });

    HapticFeedback.heavyImpact();
    _successCtrl.forward();
    _confettiCtrl.forward();

    // Auto-close after success is visible
    await Future.delayed(const Duration(milliseconds: 2400));
    if (mounted) Navigator.pop(context);
  }

  // ── Discard guard ──────────────────────────────────────────────────────────

  Future<bool> _confirmDiscard() async {
    if (!_isDirty) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        title: const Text('Discard claim?'),
        content: const Text(
            'You have unsaved information. Are you sure you want to leave?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep editing')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('Discard',
                  style:
                      TextStyle(color: AppColors.error))),
        ],
      ),
    );
    return result ?? false;
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final sheetBg =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final bottomPad = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      canPop: !_isDirty || _isSuccess,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          final ok = await _confirmDiscard();
          if (ok && mounted) Navigator.pop(context);
        }
      },
      child: FadeTransition(
        opacity: _entryFade,
        child: SlideTransition(
          position: _entrySlide,
          child: Container(
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSizes.radiusXl2)),
              boxShadow: [
                BoxShadow(
                  color:
                      Colors.black.withOpacity(isDark ? 0.35 : 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: _isSuccess
                ? _buildSuccess(isDark, theme)
                : _buildForm(
                    isDark, theme, sheetBg, bottomPad),
          ),
        ),
      ),
    );
  }

  // ── Success view ───────────────────────────────────────────────────────────

  Widget _buildSuccess(bool isDark, ThemeData theme) {
    return SizedBox(
      height: 340,
      width: double.infinity,
      child: Stack(
        children: [
          // Confetti
          AnimatedBuilder(
            animation: _confettiCtrl,
            builder: (_, __) {
              return CustomPaint(
                size: const Size(double.infinity, 340),
                painter: _ConfettiPainter(
                    particles: _confetti,
                    progress: _confettiCtrl.value),
              );
            },
          ),
          // Content
          Center(
            child: ScaleTransition(
              scale: _successScale,
              child: FadeTransition(
                opacity: _successFade,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.foundColor.withOpacity(0.12),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.foundColor.withOpacity(0.4),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 36,
                        color: AppColors.foundColor,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('Claim Submitted!',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.foundColor,
                        )),
                    const SizedBox(height: 8),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'The reporter will contact you via your preferred method.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withOpacity(0.55),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppColors.foundColor.withOpacity(0.10),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusFull),
                      ),
                      child: Text('Closing automatically…',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foundColor
                                .withOpacity(0.7),
                          )),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Form view ──────────────────────────────────────────────────────────────

  Widget _buildForm(
      bool isDark, ThemeData theme, Color sheetBg, double bottomPad) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Drag handle
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color:
                  isDark ? AppColors.borderDark : AppColors.borderLight,
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            ),
          ),
        ),

        Flexible(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
                20, 8, 20, 16 + bottomPad),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header card ──────────────────────────
                  _ItemPreviewHeader(
                      item: widget.item,
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 22),

                  // ── Proof description ────────────────────
                  _FieldLabel(
                      label: 'Proof of Ownership *',
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _proofCtrl,
                    minLines: 3,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Please describe how this item is yours';
                      }
                      if (v.trim().length < 20) {
                        return 'Please add more detail (min 20 characters)';
                      }
                      return null;
                    },
                    style: _inputStyle(isDark),
                    decoration: _inputDec(
                      hint:
                          'e.g. My name is written on the inside cover, it\'s a red notebook with a star sticker',
                      icon: Icons.description_outlined,
                      isDark: isDark,
                      theme: theme,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _HelperText(
                    text:
                        'Describe any unique detail only the owner would know.',
                    isDark: isDark,
                    theme: theme,
                  ),
                  const SizedBox(height: 18),

                  // ── Distinguishing features ──────────────
                  _FieldLabel(
                      label: 'Distinguishing Features',
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _featuresCtrl,
                    maxLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    style: _inputStyle(isDark),
                    decoration: _inputDec(
                      hint:
                          'e.g. Scratched corner, engraved initials, custom case',
                      icon: Icons.star_outline_rounded,
                      isDark: isDark,
                      theme: theme,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── Photo proof (Phase 2) ─────────────────
                  _FieldLabel(
                      label: 'Photo Proof (optional)',
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 8),
                  _PhotoProofPlaceholder(isDark: isDark, theme: theme),
                  const SizedBox(height: 22),

                  // ── Contact method ───────────────────────
                  _FieldLabel(
                      label: 'Preferred Contact *',
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 10),
                  _ContactMethodToggle(
                    selected: _contactMethod,
                    isDark: isDark,
                    theme: theme,
                    onChanged: (m) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _contactMethod = m;
                        _contactCtrl.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.08),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        )),
                    child: TextFormField(
                      key: ValueKey(_contactMethod),
                      controller: _contactCtrl,
                      keyboardType: _contactMethod.keyboard,
                      style: _inputStyle(isDark),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Please enter your ${_contactMethod.label.toLowerCase()}';
                        }
                        return null;
                      },
                      decoration: _inputDec(
                        hint: _contactMethod.hint,
                        icon: _contactMethod.icon,
                        isDark: isDark,
                        theme: theme,
                      ),
                    ),
                  ),
                  _HelperText(
                    text:
                        'Only shared with the item reporter once they accept your claim.',
                    isDark: isDark,
                    theme: theme,
                  ),
                  const SizedBox(height: 28),

                  // ── Submit button ────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: AppSizes.buttonLg,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.foundColor,
                        disabledBackgroundColor:
                            AppColors.foundColor.withOpacity(0.50),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusMd),
                        ),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white),
                              ),
                            )
                          : const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.handshake_rounded, size: 19),
                                SizedBox(width: 8),
                                Text('Submit Claim'),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      'Claims are reviewed by the item reporter before your contact is shared.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.35),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  TextStyle _inputStyle(bool isDark) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
      );

  InputDecoration _inputDec({
    required String hint,
    required IconData icon,
    required bool isDark,
    required ThemeData theme,
  }) {
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    return InputDecoration(
      hintText: hint,
      prefixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Icon(icon,
            size: 18,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiary),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 44),
    );
  }
}

// ─── Item preview header ──────────────────────────────────────────────────────

class _ItemPreviewHeader extends StatelessWidget {
  const _ItemPreviewHeader(
      {required this.item, required this.isDark, required this.theme});
  final FoundItem item;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.foundColor.withOpacity(isDark ? 0.15 : 0.08),
            AppColors.primary.withOpacity(isDark ? 0.10 : 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: AppColors.foundColor.withOpacity(0.20),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.foundColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Icon(item.icon, size: 24, color: AppColors.foundColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Claiming',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.foundColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    )),
                const SizedBox(height: 2),
                Text(item.title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(item.location,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.50),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Contact method toggle ────────────────────────────────────────────────────

class _ContactMethodToggle extends StatelessWidget {
  const _ContactMethodToggle({
    required this.selected,
    required this.isDark,
    required this.theme,
    required this.onChanged,
  });
  final _ContactMethod selected;
  final bool isDark;
  final ThemeData theme;
  final ValueChanged<_ContactMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _ContactMethod.values.map((m) {
        final isSelected = selected == m;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(m),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.foundColor.withOpacity(isDark ? 0.18 : 0.10)
                    : isDark
                        ? AppColors.surface2Dark
                        : AppColors.surface2Light,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(
                  color: isSelected
                      ? AppColors.foundColor.withOpacity(0.50)
                      : isDark
                          ? AppColors.borderDark.withOpacity(0.5)
                          : AppColors.borderLight,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(m.icon,
                      size: 20,
                      color: isSelected
                          ? AppColors.foundColor
                          : isDark
                              ? AppColors.textTertiaryDark
                              : AppColors.textTertiary),
                  const SizedBox(height: 4),
                  Text(m.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.foundColor
                            : isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondary,
                      )),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Photo proof placeholder ──────────────────────────────────────────────────

class _PhotoProofPlaceholder extends StatelessWidget {
  const _PhotoProofPlaceholder(
      {required this.isDark, required this.theme});
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Photo proof coming in Phase 2!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.info,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ));
      },
      child: Container(
        height: 80,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isDark
                ? AppColors.borderDark.withOpacity(0.5)
                : AppColors.borderLight,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined,
                size: 24,
                color: isDark
                    ? AppColors.textTertiaryDark
                    : AppColors.textTertiary),
            const SizedBox(height: 5),
            Text('Add Photo',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiary,
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Small helper widgets ─────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(
      {required this.label, required this.isDark, required this.theme});
  final String label;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondary,
        ),
      );
}

class _HelperText extends StatelessWidget {
  const _HelperText(
      {required this.text, required this.isDark, required this.theme});
  final String text;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.40),
            fontStyle: FontStyle.italic,
          ),
        ),
      );
}

// ─── Confetti painter ─────────────────────────────────────────────────────────

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.startX,
    required this.startY,
    required this.vx,
    required this.vy,
    required this.color,
    required this.size,
    required this.rotation,
  });

  final double startX, startY, vx, vy, size, rotation;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(
      {required this.particles, required this.progress});

  final List<_ConfettiParticle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    const gravity = 0.8;

    for (final p in particles) {
      final t = progress;
      final x = (p.startX + p.vx * t) * size.width;
      final y = (p.startY + p.vy * t + 0.5 * gravity * t * t) * size.height;

      final opacity = (1.0 - (t * 0.85)).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = p.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotation + t * 5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset.zero, width: p.size, height: p.size * 0.55),
            const Radius.circular(1.5)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

// ─── Simple pseudo-random (no dart:math needed for seed) ─────────────────────

class _SimplePrng {
  _SimplePrng({required int seed}) : _state = seed;
  int _state;

  double nextDouble() {
    _state = (_state * 1664525 + 1013904223) & 0xFFFFFFFF;
    return (_state & 0x7FFFFFFF) / 0x7FFFFFFF;
  }
}