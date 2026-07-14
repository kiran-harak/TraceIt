// lib/features/posts/presentation/screens/create_post_screen.dart
//
// UPDATED — adds optional Verification Question (found posts only) and
// Submit-to-Authority toggle with inline authority selector (found posts only).

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../app/app_route_paths.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/user_role.dart';
import '../../../../core/services/user_session.dart';
import '../../../found_items/presentation/widgets/submit_to_authority_sheet.dart';
import 'package:flutter_animate/flutter_animate.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data
// ─────────────────────────────────────────────────────────────────────────────

const _kCategories = [
  'Electronics',
  'Accessories',
  'Stationery',
  'Books',
  'Clothing',
  'Sports',
  'Jewellery',
  'Documents',
  'Other',
];

const _kZones = [
  'Main Building',
  'Canteen',
  'Library',
  'Sports Ground',
  'Workshop',
  'Hostel',
  'Seminar Hall',
  'Classroom Block',
  'Main Gate',
  'Other',
];

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key, this.initialType = 'lost'});

  /// 'lost' or 'found'
  final String initialType;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen>
    with TickerProviderStateMixin {
  // Tab / type
  late String _type; // 'lost' | 'found'
  late final TabController _tabCtrl;

  // Form
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _handoverCtrl = TextEditingController();
  final _rewardCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _verifQuestionCtrl = TextEditingController();
  final _verifAnswerCtrl = TextEditingController();

  String? _selectedCategory;
  String? _selectedZone;
  DateTime _date = DateTime.now();

  // Found-only
  bool _submitToAuthority = false;
  AuthorityProfile? _selectedAuthority;
  bool _hasVerifQuestion = false;
  bool _showAnswer = false;

  bool _isLoading = false;

  // Image upload
  File? _imageFile;
  final _picker = ImagePicker();

  Future<void> _pickImage() async {
    try {
      final xfile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (xfile != null) {
        setState(() => _imageFile = File(xfile.path));
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  // Entry animation
  late final AnimationController _entryCtrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _tabCtrl = TabController(
      length: 2,
      vsync: this,
      initialIndex: _type == 'lost' ? 0 : 1,
    );
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        setState(() => _type = _tabCtrl.index == 0 ? 'lost' : 'found');
      }
    });

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _handoverCtrl.dispose();
    _rewardCtrl.dispose();
    _contactCtrl.dispose();
    _verifQuestionCtrl.dispose();
    _verifAnswerCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  bool get _isFound => _type == 'found';
  Color get _accent => _isFound ? AppColors.foundColor : AppColors.lostColor;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(
          ctx,
        ).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: _accent)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      _showError('Please select a category');
      return;
    }
    if (_selectedZone == null) {
      _showError('Please select a zone / location');
      return;
    }
    if (_isFound && _submitToAuthority && _selectedAuthority == null) {
      _showError('Please select an authority to submit to');
      return;
    }

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    try {
      String? imageUrl;
      if (_imageFile != null) {
        final bytes = await _imageFile!.readAsBytes();
        final ext = _imageFile!.path.split('.').last;
        final filename = '${DateTime.now().millisecondsSinceEpoch}.$ext';
        final bucket = 'item-images';
        
        await Supabase.instance.client.storage
            .from(bucket)
            .uploadBinary(filename, bytes);
            
        imageUrl = Supabase.instance.client.storage
            .from(bucket)
            .getPublicUrl(filename);
      }

      final me = UserSession.instance;

      if (_isFound) {
        await Supabase.instance.client.from('found_items').insert({
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'category': _selectedCategory,
          'location': _selectedZone,
          'date': _date.toIso8601String(),
          'reporter_name': me.name,
          'reporter_avatar': me.initials,
          'reporter_id': me.id,
          'contact_email': _contactCtrl.text.trim(),
          'handover_location': _handoverCtrl.text.trim(),
          'verification_question': _hasVerifQuestion ? _verifQuestionCtrl.text.trim() : null,
          'verification_answer': _hasVerifQuestion ? _verifAnswerCtrl.text.trim() : null,
          'submit_to_authority': _submitToAuthority,
          'target_authority_id': _submitToAuthority ? _selectedAuthority?.id : null,
          'target_authority_name': _submitToAuthority ? _selectedAuthority?.name : null,
          if (imageUrl != null) 'image_url': imageUrl,
        }).select();
      } else {
        await Supabase.instance.client.from('lost_items').insert({
          'title': _titleCtrl.text.trim(),
          'description': _descCtrl.text.trim(),
          'category': _selectedCategory,
          'location': _selectedZone,
          'date_lost': _date.toIso8601String(),
          'reporter_name': me.name,
          'reporter_avatar': me.initials,
          'reporter_id': me.id,
          'contact_email': _contactCtrl.text.trim(),
          'reward': _rewardCtrl.text.trim().isEmpty ? null : _rewardCtrl.text.trim(),
          if (imageUrl != null) 'image_url': imageUrl,
        }).select();
      }

      if (!mounted) return;

      // Smart Matching Logic — find potential matches from opposite table
      List<Map<String, dynamic>> potentialMatches = [];
      try {
        if (_isFound) {
          potentialMatches = await Supabase.instance.client
              .from('lost_items')
              .select()
              .eq('category', _selectedCategory!)
              .eq('location', _selectedZone!)
              .limit(5);
        } else {
          potentialMatches = await Supabase.instance.client
              .from('found_items')
              .select()
              .eq('category', _selectedCategory!)
              .eq('location', _selectedZone!)
              .limit(5);
        }
      } catch (_) {
        // Smart matching is optional — don't fail submission on match query errors
      }

      setState(() => _isLoading = false);
      HapticFeedback.heavyImpact();

      if (!mounted) return;
      final router = GoRouter.of(context);

      if (potentialMatches.isNotEmpty) {
        _showSuccess(message: 'Post created! We found some potential matches.');
        router.goNamed(
          AppRoutePaths.smartMatchName,
          extra: {
            'matches': potentialMatches,
            'isLookingForLostItems': _isFound,
          },
        );
      } else {
        _showSuccess();
      }
    } catch (e) {
      debugPrint('Error creating post: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('Error: $e');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccess({String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark
              ? AppColors.surfaceDark
              : AppColors.surfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isFound
                        ? AppColors.foundGradient
                        : AppColors.lostGradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _isFound ? 'Found Item Posted!' : 'Lost Item Posted!',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message ??
                    (_isFound
                        ? (_submitToAuthority
                            ? 'Your post is live. ${_selectedAuthority?.name ?? 'The authority'} will be notified.'
                            : 'Your found post is live. Others can now claim the item.')
                        : 'Your lost post is live. We\'ll notify you when a match is found.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMid(isDark),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _buildAppBar(theme, isDark),
      body: FadeTransition(
        opacity: _fade,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
            children: [
              // Type Tabs
              _TypeTabBar(tabCtrl: _tabCtrl, isDark: isDark),
              const SizedBox(height: 24),

              // ── Core Fields ──────────────────────────────────────────────
              _SectionLabel(label: 'Photo (optional)', isDark: isDark),
              const SizedBox(height: 10),
              _ImagePickerWidget(
                imageFile: _imageFile,
                isDark: isDark,
                accent: _accent,
                onTap: _pickImage,
              ),
              const SizedBox(height: 16),
              
              _SectionLabel(label: 'Item Details', isDark: isDark),
              const SizedBox(height: 12),
              _AppTextField(
                controller: _titleCtrl,
                label: 'Item Title',
                hint: _isFound
                    ? 'e.g. Black Leather Wallet'
                    : 'e.g. Blue Water Bottle',
                icon: Icons.label_rounded,
                isDark: isDark,
                accent: _accent,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 12),
              _AppTextField(
                controller: _descCtrl,
                label: 'Description',
                hint: _isFound
                    ? 'Describe the item — colour, brand, distinguishing features…'
                    : 'Describe what you lost and any identifying details…',
                icon: Icons.description_rounded,
                isDark: isDark,
                accent: _accent,
                maxLines: 4,
                validator: (v) => v == null || v.trim().length < 20
                    ? 'Please write at least 20 characters'
                    : null,
              ),
              const SizedBox(height: 16),

              // Category
              _SectionLabel(label: 'Category', isDark: isDark),
              const SizedBox(height: 10),
              _CategoryGrid(
                categories: _kCategories,
                selected: _selectedCategory,
                accent: _accent,
                isDark: isDark,
                onSelect: (c) => setState(() => _selectedCategory = c),
              ),
              const SizedBox(height: 16),

              // Zone
              _SectionLabel(
                label: _isFound ? 'Where was it found?' : 'Where was it lost?',
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _ZoneDropdown(
                zones: _kZones,
                selected: _selectedZone,
                accent: _accent,
                isDark: isDark,
                onChanged: (z) => setState(() => _selectedZone = z),
              ),
              const SizedBox(height: 16),

              // Date
              _SectionLabel(
                label: _isFound ? 'Date Found' : 'Date Lost',
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _DatePicker(
                date: _date,
                accent: _accent,
                isDark: isDark,
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),

              // Contact email
              _SectionLabel(label: 'Your Contact Email', isDark: isDark),
              const SizedBox(height: 10),
              _AppTextField(
                controller: _contactCtrl,
                label: 'College Email',
                hint: 'yourname@spit.ac.in',
                icon: Icons.email_outlined,
                isDark: isDark,
                accent: _accent,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Found-only: Handover Location ────────────────────────────
              if (_isFound) ...[
                _SectionLabel(
                  label: 'Where can it be collected?',
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                _AppTextField(
                  controller: _handoverCtrl,
                  label: 'Handover / Collection Location',
                  hint: 'e.g. Library Help Desk, Room 201…',
                  icon: Icons.storefront_rounded,
                  isDark: isDark,
                  accent: _accent,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Please specify where to collect the item'
                      : null,
                ),
                const SizedBox(height: 20),

                // ── Verification Question ────────────────────────────────
                _ToggleSection(
                  title: 'Add Verification Question',
                  subtitle:
                      'Only the true owner can answer this — prevents false claims',
                  icon: Icons.lock_outline_rounded,
                  value: _hasVerifQuestion,
                  isDark: isDark,
                  accent: _accent,
                  onChanged: (v) => setState(() => _hasVerifQuestion = v),
                ),
                if (_hasVerifQuestion) ...[
                  const SizedBox(height: 12),
                  _AppTextField(
                    controller: _verifQuestionCtrl,
                    label: 'Question',
                    hint: 'e.g. What colour is the lining inside the wallet?',
                    icon: Icons.help_outline_rounded,
                    isDark: isDark,
                    accent: _accent,
                    validator: (v) =>
                        _hasVerifQuestion && (v == null || v.trim().isEmpty)
                        ? 'Please enter a verification question'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  _AppTextField(
                    controller: _verifAnswerCtrl,
                    label: 'Expected Answer (case-insensitive)',
                    hint: 'e.g. red',
                    icon: Icons.check_circle_outline_rounded,
                    isDark: isDark,
                    accent: _accent,
                    obscureText: !_showAnswer,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showAnswer
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 18,
                        color: AppColors.textLow(isDark),
                      ),
                      onPressed: () =>
                          setState(() => _showAnswer = !_showAnswer),
                    ),
                    validator: (v) =>
                        _hasVerifQuestion && (v == null || v.trim().isEmpty)
                        ? 'Please enter the expected answer'
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      'Tip: keep the answer short (1–3 words) so claimants can type it easily.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textLow(isDark),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Submit to Authority ──────────────────────────────────
                _ToggleSection(
                  title: 'Submit to Campus Authority',
                  subtitle:
                      'Hand the item to security, admin, or a staff member for safe keeping',
                  icon: Icons.security_rounded,
                  value: _submitToAuthority,
                  isDark: isDark,
                  accent: AppColors.teal,
                  onChanged: (v) => setState(() {
                    _submitToAuthority = v;
                    if (!v) _selectedAuthority = null;
                  }),
                ),
                if (_submitToAuthority) ...[
                  const SizedBox(height: 12),
                  _AuthoritySelector(
                    selected: _selectedAuthority,
                    isDark: isDark,
                    onSelect: (a) => setState(() => _selectedAuthority = a),
                  ),
                  const SizedBox(height: 16),
                ],
              ],

              // ── Lost-only: Reward ─────────────────────────────────────
              if (!_isFound) ...[
                _SectionLabel(label: 'Reward (optional)', isDark: isDark),
                const SizedBox(height: 10),
                _AppTextField(
                  controller: _rewardCtrl,
                  label: 'Reward',
                  hint: 'e.g. ₹200, Treat at canteen…',
                  icon: Icons.card_giftcard_rounded,
                  isDark: isDark,
                  accent: _accent,
                ),
                const SizedBox(height: 16),
              ],

              const SizedBox(height: 8),
            ],
          ).animate().fade(duration: 400.ms).slideY(begin: 0.05, curve: Curves.easeOutCubic),
        ),
      ),
      bottomNavigationBar: _SubmitBar(
        isDark: isDark,
        isLoading: _isLoading,
        isFound: _isFound,
        accent: _accent,
        onSubmit: _submit,
      ),
    );
  }

  AppBar _buildAppBar(ThemeData theme, bool isDark) {
    return AppBar(
      backgroundColor: theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Icon(
          Icons.close_rounded,
          size: 22,
          color: AppColors.textHigh(isDark),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        _isFound ? 'Report Found Item' : 'Report Lost Item',
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.divider(isDark)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Type Tab Bar
// ─────────────────────────────────────────────────────────────────────────────

class _TypeTabBar extends StatelessWidget {
  const _TypeTabBar({required this.tabCtrl, required this.isDark});
  final TabController tabCtrl;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: TabBar(
        controller: tabCtrl,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          gradient: LinearGradient(
            colors: tabCtrl.index == 0
                ? AppColors.lostGradient
                : AppColors.foundGradient,
          ),
          boxShadow: [
            BoxShadow(
              color:
                  (tabCtrl.index == 0
                          ? AppColors.lostColor
                          : AppColors.foundColor)
                      .withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textMid(isDark),
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        tabs: const [
          Tab(text: '🔍 Lost Something'),
          Tab(text: '✅ Found Something'),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Section Label
// ─────────────────────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.isDark});
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.textMid(isDark),
        letterSpacing: 0.4,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// App Text Field
// ─────────────────────────────────────────────────────────────────────────────

class _AppTextField extends StatelessWidget {
  const _AppTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.isDark,
    required this.accent,
    this.maxLines = 1,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool isDark;
  final Color accent;
  final int maxLines;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final fill = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textHigh(isDark),
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13, color: AppColors.textLow(isDark)),
        labelStyle: TextStyle(fontSize: 13, color: AppColors.textMid(isDark)),
        prefixIcon: Icon(icon, size: 18, color: accent),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.softBorder(isDark)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.softBorder(isDark)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category Grid
// ─────────────────────────────────────────────────────────────────────────────

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.onSelect,
  });
  final List<String> categories;
  final String? selected;
  final Color accent;
  final bool isDark;
  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((c) {
        final isSelected = c == selected;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onSelect(c);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: isSelected
                  ? accent
                  : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              border: Border.all(
                color: isSelected ? accent : AppColors.softBorder(isDark),
              ),
            ),
            child: Text(
              c,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textMid(isDark),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Zone Dropdown
// ─────────────────────────────────────────────────────────────────────────────

class _ZoneDropdown extends StatelessWidget {
  const _ZoneDropdown({
    required this.zones,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.onChanged,
  });
  final List<String> zones;
  final String? selected;
  final Color accent;
  final bool isDark;
  final void Function(String?) onChanged;

  @override
  Widget build(BuildContext context) {
    final fill = isDark ? AppColors.surface2Dark : AppColors.surface2Light;
    return DropdownButtonFormField<String>(
      value: selected,
      hint: Text(
        'Select zone / location',
        style: TextStyle(fontSize: 13, color: AppColors.textLow(isDark)),
      ),
      items: zones
          .map((z) => DropdownMenuItem(value: z, child: Text(z)))
          .toList(),
      onChanged: onChanged,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textHigh(isDark),
      ),
      dropdownColor: fill,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.place_rounded, size: 18, color: accent),
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.softBorder(isDark)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: AppColors.softBorder(isDark)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date Picker
// ─────────────────────────────────────────────────────────────────────────────

class _DatePicker extends StatelessWidget {
  const _DatePicker({
    required this.date,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });
  final DateTime date;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final formatted = '${date.day} ${months[date.month - 1]} ${date.year}';
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: AppColors.softBorder(isDark)),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 18, color: accent),
            const SizedBox(width: 12),
            Text(
              formatted,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textHigh(isDark),
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textLow(isDark),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Toggle Section
// ─────────────────────────────────────────────────────────────────────────────

class _ToggleSection extends StatelessWidget {
  const _ToggleSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.isDark,
    required this.accent,
    required this.onChanged,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final bool isDark;
  final Color accent;
  final void Function(bool) onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: value
              ? accent.withOpacity(isDark ? 0.10 : 0.06)
              : (isDark ? AppColors.surface2Dark : AppColors.surface2Light),
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: value
                ? accent.withOpacity(0.35)
                : AppColors.softBorder(isDark),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textHigh(isDark),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textLow(isDark),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeColor: accent,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Authority Selector (inline — shows DummyAuthorities list)
// ─────────────────────────────────────────────────────────────────────────────

class _AuthoritySelector extends StatelessWidget {
  const _AuthoritySelector({
    required this.selected,
    required this.isDark,
    required this.onSelect,
  });
  final AuthorityProfile? selected;
  final bool isDark;
  final void Function(AuthorityProfile) onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Authority',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textLow(isDark),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        ...DummyAuthorities.all.map((auth) {
          final isSelected = auth.id == selected?.id;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onSelect(auth);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.teal.withOpacity(isDark ? 0.12 : 0.07)
                    : (isDark
                          ? AppColors.surface2Dark
                          : AppColors.surface2Light),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(
                  color: isSelected
                      ? AppColors.teal.withOpacity(0.4)
                      : AppColors.softBorder(isDark),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: auth.role.color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      auth.role.icon,
                      size: 18,
                      color: auth.role.color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textHigh(isDark),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: auth.role.color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                auth.role.badgeLabel,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: auth.role.color,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              auth.postLocation ?? auth.department,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textLow(isDark),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.teal,
                      size: 20,
                    )
                  else
                    Icon(
                      Icons.radio_button_unchecked_rounded,
                      color: AppColors.textLow(isDark),
                      size: 20,
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Submit Bar
// ─────────────────────────────────────────────────────────────────────────────

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.isDark,
    required this.isLoading,
    required this.isFound,
    required this.accent,
    required this.onSubmit,
  });
  final bool isDark;
  final bool isLoading;
  final bool isFound;
  final Color accent;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        14 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        border: Border(top: BorderSide(color: AppColors.divider(isDark))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.20 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isLoading ? null : onSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            disabledBackgroundColor: accent.withOpacity(0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            ),
            elevation: 0,
          ),
          child: isLoading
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
                    Icon(
                      isFound
                          ? Icons.check_circle_rounded
                          : Icons.search_rounded,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      isFound ? 'Post Found Item' : 'Post Lost Item',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Image Picker Widget
// ─────────────────────────────────────────────────────────────────────────────

class _ImagePickerWidget extends StatelessWidget {
  const _ImagePickerWidget({
    required this.imageFile,
    required this.isDark,
    required this.accent,
    required this.onTap,
  });
  final File? imageFile;
  final bool isDark;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: imageFile != null ? accent : AppColors.softBorder(isDark),
            width: imageFile != null ? 1.5 : 1,
          ),
          image: imageFile != null
              ? DecorationImage(
                  image: FileImage(imageFile!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: imageFile == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_rounded, size: 32, color: accent),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to add photo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMid(isDark),
                    ),
                  ),
                ],
              )
            : Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ),
      ),
    );
  }
}
