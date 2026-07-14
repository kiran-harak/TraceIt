// lib/features/found_items/presentation/widgets/claim_verification_sheet.dart
//
// Bottom sheet for the claim verification flow:
//   1. Claimant enters their name
//   2. If item has a verification question → must answer correctly
//   3. On success → chat unlocks, identity reveal scheduled

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/models/audit_log_entry.dart';
import '../../domain/found_item_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Public helper — call this instead of using showModalBottomSheet directly
// ─────────────────────────────────────────────────────────────────────────────

Future<void> showClaimVerificationSheet(
  BuildContext context, {
  required FoundItem item,
  required void Function(String claimantName, AuditLogEntry logEntry)
  onVerified,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ClaimVerificationSheet(item: item, onVerified: onVerified),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Sheet State Enum
// ─────────────────────────────────────────────────────────────────────────────

enum _SheetState { idle, loading, error, success }

// ─────────────────────────────────────────────────────────────────────────────
// ClaimVerificationSheet
// ─────────────────────────────────────────────────────────────────────────────

class ClaimVerificationSheet extends StatefulWidget {
  const ClaimVerificationSheet({
    super.key,
    required this.item,
    required this.onVerified,
  });

  final FoundItem item;
  final void Function(String claimantName, AuditLogEntry logEntry) onVerified;

  @override
  State<ClaimVerificationSheet> createState() => _ClaimVerificationSheetState();
}

class _ClaimVerificationSheetState extends State<ClaimVerificationSheet>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();

  _SheetState _state = _SheetState.idle;
  String _errorMsg = '';

  // Shake animation on wrong answer
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;

  // Success scale animation
  late final AnimationController _successCtrl;
  late final Animation<double> _successScale;

  bool get _hasQuestion => widget.item.hasVerificationQuestion;

  @override
  void initState() {
    super.initState();

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8, end: 8), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8, end: -6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _successScale = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _successCtrl.dispose();
    _nameCtrl.dispose();
    _answerCtrl.dispose();
    super.dispose();
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.mediumImpact();
    setState(() => _state = _SheetState.loading);
    await Future.delayed(const Duration(milliseconds: 800));

    // Verify answer (if question exists)
    if (_hasQuestion &&
        !widget.item.checkVerificationAnswer(_answerCtrl.text)) {
      HapticFeedback.vibrate();
      setState(() {
        _state = _SheetState.error;
        _errorMsg = 'Incorrect answer. Please try again.';
      });
      _shakeCtrl.forward(from: 0);
      return;
    }

    // Build the audit log entry
    final log = AuditLogFactory.claimVerified(
      actorId: 'local_${DateTime.now().millisecondsSinceEpoch}',
      actorName: _nameCtrl.text.trim(),
    );

    setState(() => _state = _SheetState.success);
    await _successCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      Navigator.of(context).pop();
      widget.onVerified(_nameCtrl.text.trim(), log);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.softBorder(isDark),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          if (_state == _SheetState.success)
            _SuccessView(scaleAnim: _successScale)
          else ...[
            _Header(item: widget.item, isDark: isDark, theme: theme),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name field
                  _FieldLabel(label: 'Your Full Name', isDark: isDark),
                  const SizedBox(height: 6),
                  _InputField(
                    controller: _nameCtrl,
                    hint: 'e.g. Arjun Mehta',
                    icon: Icons.person_outline_rounded,
                    isDark: isDark,
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'Please enter your name'
                        : null,
                  ),

                  if (_hasQuestion) ...[
                    const SizedBox(height: 16),
                    _QuestionBox(
                      question: widget.item.verificationQuestion!,
                      isDark: isDark,
                      theme: theme,
                    ),
                    const SizedBox(height: 12),
                    _FieldLabel(label: 'Your Answer', isDark: isDark),
                    const SizedBox(height: 6),
                    AnimatedBuilder(
                      animation: _shakeAnim,
                      builder: (_, child) => Transform.translate(
                        offset: Offset(_shakeAnim.value, 0),
                        child: child,
                      ),
                      child: _InputField(
                        controller: _answerCtrl,
                        hint: 'Type your answer here',
                        icon: Icons.help_outline_rounded,
                        isDark: isDark,
                        hasError: _state == _SheetState.error,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                  ],

                  if (_state == _SheetState.error) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 14,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _errorMsg,
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _state == _SheetState.loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.foundColor,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppColors.foundColor
                            .withOpacity(0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusLg,
                          ),
                        ),
                        elevation: 0,
                      ),
                      child: _state == _SheetState.loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _hasQuestion
                                  ? 'Submit & Verify'
                                  : 'Confirm Claim',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      _hasQuestion
                          ? 'Chat unlocks only after correct verification'
                          : 'You will be connected with the finder anonymously',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textLow(isDark),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.item,
    required this.isDark,
    required this.theme,
  });
  final FoundItem item;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.foundColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(item.icon, color: AppColors.foundColor, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Claim this item',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textHigh(isDark),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.title,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMid(isDark),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuestionBox extends StatelessWidget {
  const _QuestionBox({
    required this.question,
    required this.isDark,
    required this.theme,
  });
  final String question;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(isDark ? 0.10 : 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verification Question',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  question,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textHigh(isDark),
                    fontWeight: FontWeight.w600,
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

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.isDark});
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textMid(isDark),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.isDark,
    this.validator,
    this.hasError = false,
  });
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isDark;
  final String? Function(String?)? validator;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      textCapitalization: TextCapitalization.sentences,
      style: TextStyle(
        color: AppColors.textHigh(isDark),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.textLow(isDark), fontSize: 14),
        prefixIcon: Icon(icon, size: 18, color: AppColors.textMid(isDark)),
        filled: true,
        fillColor: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.softBorder(isDark)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(
            color: hasError
                ? AppColors.error.withOpacity(0.5)
                : AppColors.softBorder(isDark),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(
            color: hasError ? AppColors.error : AppColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        errorStyle: const TextStyle(fontSize: 11),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.scaleAnim});
  final Animation<double> scaleAnim;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          ScaleTransition(
            scale: scaleAnim,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.foundColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.foundColor,
                size: 38,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Claim Verified!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Chat is now unlocked.\nYou can now message the finder.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
