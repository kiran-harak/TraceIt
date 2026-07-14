// lib/features/auth/presentation/screens/register_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../app/routes.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/services/user_session.dart'; // ← NEW

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {

  final _formKey           = GlobalKey<FormState>();
  final _nameController    = TextEditingController();
  final _emailController   = TextEditingController();
  final _passController    = TextEditingController();
  final _confirmController = TextEditingController();

  bool    _obscurePass    = true;
  bool    _obscureConfirm = true;
  bool    _acceptedTerms  = false;
  bool    _isLoading      = false;

  String? _selectedDept;
  String? _selectedYear;

  late final AnimationController _entryController;
  late final Animation<double>    _fadeAnim;
  late final Animation<Offset>    _slideAnim;

  static const List<String> _departments = [
    'Computer Engineering',
    'Information Technology',
    'Electronics & Telecomm.',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Other',
  ];

  static const List<String> _years = [
    'FE', 'SE', 'TE', 'BE', 'Faculty', 'Staff',
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _fadeAnim = CurvedAnimation(
        parent: _entryController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _entryController.forward();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedDept == null) { _showSnack('Please select your department.'); return; }
    if (_selectedYear == null) { _showSnack('Please select your year.');       return; }
    if (!_acceptedTerms)       { _showSnack('Please accept the terms.');       return; }

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();
    FocusScope.of(context).unfocus();

    try {
      final res = await Supabase.instance.client.auth.signUp(
        email:    _emailController.text.trim(),
        password: _passController.text,
      );

      final user = res.user;
      if (user != null) {
        await Supabase.instance.client.from('profiles').insert({
          'id':     user.id,
          'name':   _nameController.text.trim(),
          'email':  _emailController.text.trim(),
          'year':   _selectedYear,
          'branch': _selectedDept,
          'role':   'student',
        }).select();
      }

      if (!mounted) return;

      // ── FIXED: save user data so ProfileScreen can display it ──────────────
      UserSession.instance.id     = user?.id ?? '';
      UserSession.instance.name   = _nameController.text.trim();
      UserSession.instance.email  = _emailController.text.trim();
      UserSession.instance.year   = _selectedYear ?? '';
      UserSession.instance.branch = _selectedDept ?? '';

      setState(() => _isLoading = false);

      context.go(AppRoutes.home);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack(e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Failed to register. Please try again.');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:         Text(message),
        behavior:        SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin:   const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ── The rest of the build method is unchanged — keep your existing ──────────
  // ── _RegisterHero, _SectionCard, _LabeledField, etc. widgets below ─────────
  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _RegisterHero(onBack: () => context.pop()),

            FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
                  child: Form(
                    key:      _formKey,
                    onChanged: () => setState(() {}),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // ── Personal info card ────────────────────────────
                        _SectionCard(
                          title:  'Personal Info',
                          isDark: isDark,
                          children: [
                            _LabeledField(
                              label: 'Full Name',
                              child: TextFormField(
                                controller: _nameController,
                                validator:  Validators.fullName,
                                textCapitalization: TextCapitalization.words,
                                style: _inputStyle(isDark),
                                decoration: _inputDec(
                                  hint: 'As per your college ID',
                                  icon: Icons.person_outline_rounded,
                                  isDark: isDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _LabeledField(
                              label: 'College Email',
                              child: TextFormField(
                                controller:   _emailController,
                                validator:    Validators.spitEmail,
                                keyboardType: TextInputType.emailAddress,
                                textCapitalization: TextCapitalization.none,
                                style: _inputStyle(isDark),
                                decoration: _inputDec(
                                  hint:   'yourname@spit.ac.in',
                                  icon:   Icons.email_outlined,
                                  isDark: isDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _DropdownField(
                              label:     'Department',
                              hint:      'Select your department',
                              value:     _selectedDept,
                              items:     _departments,
                              isDark:    isDark,
                              onChanged: (val) =>
                                  setState(() => _selectedDept = val),
                            ),
                            const SizedBox(height: 16),
                            _YearSelector(
                              selected:   _selectedYear,
                              years:      _years,
                              isDark:     isDark,
                              onSelected: (yr) =>
                                  setState(() => _selectedYear = yr),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ── Password card ─────────────────────────────────
                        _SectionCard(
                          title:  'Security',
                          isDark: isDark,
                          children: [
                            _LabeledField(
                              label: 'Password',
                              child: TextFormField(
                                controller:    _passController,
                                validator:     Validators.password,
                                obscureText:   _obscurePass,
                                style: _inputStyle(isDark),
                                decoration: _inputDec(
                                  hint:   'Min. 8 characters',
                                  icon:   Icons.lock_outline_rounded,
                                  isDark: isDark,
                                  suffix: IconButton(
                                    icon: Icon(_obscurePass
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined),
                                    onPressed: () =>
                                        setState(() => _obscurePass = !_obscurePass),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _LabeledField(
                              label: 'Confirm Password',
                              child: TextFormField(
                                controller:  _confirmController,
                                obscureText: _obscureConfirm,
                                style: _inputStyle(isDark),
                                validator: (v) {
                                  if (v != _passController.text) {
                                    return 'Passwords do not match';
                                  }
                                  return null;
                                },
                                decoration: _inputDec(
                                  hint:   'Re-enter your password',
                                  icon:   Icons.lock_outline_rounded,
                                  isDark: isDark,
                                  suffix: IconButton(
                                    icon: Icon(_obscureConfirm
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined),
                                    onPressed: () => setState(
                                        () => _obscureConfirm = !_obscureConfirm),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ── Terms ─────────────────────────────────────────
                        _TermsRow(
                          accepted: _acceptedTerms,
                          isDark:   isDark,
                          onChanged: (v) =>
                              setState(() => _acceptedTerms = v ?? false),
                        ),

                        const SizedBox(height: 28),

                        // ── Submit ────────────────────────────────────────
                        AppButton(
                          label:     'Create Account',
                          isLoading: _isLoading,
                          onPressed: _register,
                        ),

                        const SizedBox(height: 20),

                        // ── Login link ────────────────────────────────────
                        Center(
                          child: TextButton(
                            onPressed: () => context.pop(),
                            child: RichText(
                              text: TextSpan(
                                text: 'Already have an account? ',
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondary,
                                  fontSize: 13.5,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Sign In',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.primaryLight
                                          : AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────
  TextStyle _inputStyle(bool isDark) => TextStyle(
        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
        fontSize: 14.5,
      );

  InputDecoration _inputDec({
    required String hint,
    required IconData icon,
    required bool isDark,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText:        hint,
      prefixIcon:      Icon(icon, size: 20),
      suffixIcon:      suffix,
      contentPadding:  const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    );
  }
}

// ── Sub-widgets (unchanged from original) ──────────────────────────────────

class _RegisterHero extends StatelessWidget {
  const _RegisterHero({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        bottom: 32,
        left: 20,
        right: 20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.15),
              padding: const EdgeInsets.all(8),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Create Account',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5)),
          const SizedBox(height: 6),
          Text('Join the SPIT Lost & Found community',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.80),
                  fontSize: 13.5)),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(
      {required this.title, required this.isDark, required this.children});
  final String title;
  final bool isDark;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(title,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondary,
                letterSpacing: 0.6)),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondary)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.isDark,
    required this.onChanged,
  });
  final String label;
  final String hint;
  final String? value;
  final List<String> items;
  final bool isDark;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return _LabeledField(
      label: label,
      child: DropdownButtonFormField<String>(
        value: value,
        hint: Text(hint),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        validator: (v) => v == null ? 'Please select $label' : null,
      ),
    );
  }
}

class _YearSelector extends StatelessWidget {
  const _YearSelector({
    required this.selected,
    required this.years,
    required this.isDark,
    required this.onSelected,
  });
  final String? selected;
  final List<String> years;
  final bool isDark;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return _LabeledField(
      label: 'Year / Role',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: years.map((yr) {
          final isSelected = yr == selected;
          return ChoiceChip(
            label: Text(yr),
            selected: isSelected,
            onSelected: (_) => onSelected(yr),
          );
        }).toList(),
      ),
    );
  }
}

class _TermsRow extends StatelessWidget {
  const _TermsRow(
      {required this.accepted,
      required this.isDark,
      required this.onChanged});
  final bool accepted;
  final bool isDark;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(value: accepted, onChanged: onChanged),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            'I agree to the Terms of Service and Privacy Policy',
            style: TextStyle(
              fontSize: 12.5,
              color:
                  isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
