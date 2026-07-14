import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../lost_items/domain/lost_item_model.dart';
import '../../../found_items/domain/found_item_model.dart';

class EditPostScreen extends StatefulWidget {
  const EditPostScreen({
    super.key,
    this.lostItem,
    this.foundItem,
  }) : assert(
            (lostItem != null) ^ (foundItem != null),
            'Pass exactly one of lostItem or foundItem');

  final LostItem? lostItem;
  final FoundItem? foundItem;

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen>
    with SingleTickerProviderStateMixin {
  // ── Controllers ────────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _contactCtrl;
  late final TextEditingController _rewardCtrl;
  late final TextEditingController _handoverCtrl;

  // ── State ──────────────────────────────────────────────────────────────────
  late String _selectedCategory;
  late String _selectedZone;
  late DateTime _selectedDate;
  bool _isLoading = false;
  bool _isDirty = false;

  bool get _isLost => widget.lostItem != null;

  // ── Entry animation ────────────────────────────────────────────────────────
  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  // ── Categories + zones (same as CreatePostScreen) ──────────────────────────
  static final _categories = [
    {'label': 'Electronics', 'icon': Icons.devices_rounded},
    {'label': 'Accessories', 'icon': Icons.watch_rounded},
    {'label': 'Clothing', 'icon': Icons.checkroom_rounded},
    {'label': 'ID Cards', 'icon': Icons.badge_outlined},
    {'label': 'Books', 'icon': Icons.menu_book_rounded},
    {'label': 'Keys', 'icon': Icons.key_rounded},
    {'label': 'Bags', 'icon': Icons.backpack_rounded},
    {'label': 'Stationery', 'icon': Icons.edit_rounded},
    {'label': 'Jewellery', 'icon': Icons.diamond_rounded},
    {'label': 'Sports', 'icon': Icons.sports_cricket_rounded},
    {'label': 'Others', 'icon': Icons.category_outlined},
  ];

  @override
  void initState() {
    super.initState();

    // Pre-fill from item
    if (_isLost) {
      final item = widget.lostItem!;
      _titleCtrl = TextEditingController(text: item.title);
      _descCtrl = TextEditingController(text: item.description);
      _contactCtrl = TextEditingController(text: item.contactEmail ?? '');
      _rewardCtrl = TextEditingController(text: item.reward ?? '');
      _handoverCtrl = TextEditingController();
      _selectedCategory = item.category;
      _selectedZone = item.location;
      _selectedDate = item.dateLost;
    } else {
      final item = widget.foundItem!;
      _titleCtrl = TextEditingController(text: item.title);
      _descCtrl = TextEditingController(text: item.description);
      _contactCtrl = TextEditingController(text: item.contactEmail ?? '');
      _rewardCtrl = TextEditingController();
      _handoverCtrl =
          TextEditingController(text: item.handoverLocation ?? '');
      _selectedCategory = item.category;
      _selectedZone = item.location;
      _selectedDate = item.date;
    }

    // Dirty listeners
    for (final ctrl in [
      _titleCtrl,
      _descCtrl,
      _contactCtrl,
      _rewardCtrl,
      _handoverCtrl
    ]) {
      ctrl.addListener(_markDirty);
    }

    // Entry animation
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 480));
    _fadeAnim =
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    WidgetsBinding.instance.addPostFrameCallback((_) => _entryCtrl.forward());
  }

  void _markDirty() {
    if (!_isDirty) setState(() => _isDirty = true);
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    for (final ctrl in [
      _titleCtrl,
      _descCtrl,
      _contactCtrl,
      _rewardCtrl,
      _handoverCtrl
    ]) {
      ctrl.removeListener(_markDirty);
      ctrl.dispose();
    }
    super.dispose();
  }

  // ── Discard guard ──────────────────────────────────────────────────────────
  Future<bool> _onWillPop() async {
    if (!_isDirty) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved edits. Leave without saving?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep editing')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // ── Date picker ───────────────────────────────────────────────────────────
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now.subtract(const Duration(days: 90)),
      lastDate: now,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx)
              .colorScheme
              .copyWith(primary: _isLost ? AppColors.lostColor : AppColors.foundColor),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
        _isDirty = true;
      });
    }
  }

  // ── Delete ────────────────────────────────────────────────────────────────
  Future<void> _deletePost() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusLg)),
        title: const Text('Delete post?'),
        content: const Text(
            'This will permanently remove your post. This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                elevation: 0),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      HapticFeedback.heavyImpact();
      // Phase 2: Firestore delete
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text(AppStrings.successPostDeleted),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        margin:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ));
      // Pop twice: detail screen → list
      Navigator.of(context)
        ..pop()   // close edit screen
        ..pop();  // close detail screen
    }
  }

  // ── Save ──────────────────────────────────────────────────────────────────
  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);

    // Phase 2: Firestore update
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;

    setState(() => _isLoading = false);
    HapticFeedback.heavyImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Post updated successfully!'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.success,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      duration: const Duration(seconds: 3),
    ));
    Navigator.pop(context);
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor =
        _isLost ? AppColors.lostColor : AppColors.foundColor;

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) {
          final ok = await _onWillPop();
          if (ok && mounted) Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(_isLost ? 'Edit Lost Post' : 'Edit Found Post'),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              if (await _onWillPop() && mounted) Navigator.pop(context);
            },
          ),
          actions: [
            // Delete icon
            IconButton(
              icon: Icon(Icons.delete_outline_rounded,
                  color: AppColors.error.withOpacity(0.80)),
              tooltip: 'Delete post',
              onPressed: _deletePost,
            ),
            const SizedBox(width: 4),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              color: _isDirty
                  ? accentColor.withOpacity(0.55)
                  : Colors.transparent,
            ),
          ),
        ),
        body: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                  20, 16, 20, AppSizes.scrollBottomPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Change indicator banner ──────────────
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: _isDirty
                          ? Container(
                              key: const ValueKey('dirty'),
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              decoration: BoxDecoration(
                                color: accentColor.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(
                                    AppSizes.radiusMd),
                                border: Border.all(
                                    color: accentColor.withOpacity(0.25)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.edit_note_rounded,
                                      size: 16, color: accentColor),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Unsaved changes',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: accentColor,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(key: ValueKey('clean')),
                    ),

                    // ── Title ──────────────────────────────
                    _FormCard(isDark: isDark, children: [
                      _SectionLabel(
                          label: 'Item Details', isDark: isDark, theme: theme),
                      const SizedBox(height: 14),
                      _FieldLabel(
                          label: 'Title', isDark: isDark, theme: theme),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _titleCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        validator: (v) => v == null || v.trim().length < 4
                            ? 'Title must be at least 4 characters'
                            : null,
                        style: _inputStyle(isDark),
                        decoration: _inputDec(
                            hint: 'e.g. Black OnePlus Earbuds',
                            icon: Icons.title_rounded,
                            isDark: isDark),
                      ),
                      const SizedBox(height: 14),
                      _FieldLabel(
                          label: 'Description',
                          isDark: isDark,
                          theme: theme),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descCtrl,
                        minLines: 3,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        validator: (v) => v == null || v.trim().length < 10
                            ? 'Please add more detail (min 10 chars)'
                            : null,
                        style: _inputStyle(isDark),
                        decoration: _inputDec(
                            hint:
                                'Describe colour, brand, any unique marks',
                            icon: Icons.description_outlined,
                            isDark: isDark),
                      ),
                    ]),
                    const SizedBox(height: 14),

                    // ── Category ───────────────────────────
                    _FormCard(isDark: isDark, children: [
                      _SectionLabel(
                          label: 'Category', isDark: isDark, theme: theme),
                      const SizedBox(height: 12),
                      _CategoryGrid(
                        categories: _categories,
                        selected: _selectedCategory,
                        accentColor: accentColor,
                        isDark: isDark,
                        onSelected: (cat) => setState(() {
                          _selectedCategory = cat;
                          _isDirty = true;
                        }),
                      ),
                    ]),
                    const SizedBox(height: 14),

                    // ── Zone + Date ────────────────────────
                    _FormCard(isDark: isDark, children: [
                      _SectionLabel(
                          label: 'Where & When',
                          isDark: isDark,
                          theme: theme),
                      const SizedBox(height: 14),
                      _FieldLabel(
                          label: _isLost ? 'Last Seen Zone' : 'Found Zone',
                          isDark: isDark,
                          theme: theme),
                      const SizedBox(height: 6),
                      _ZoneDropdown(
                        selected: _selectedZone,
                        isDark: isDark,
                        accentColor: accentColor,
                        onChanged: (z) => setState(() {
                          _selectedZone = z;
                          _isDirty = true;
                        }),
                      ),
                      const SizedBox(height: 14),
                      _FieldLabel(
                          label: 'Date', isDark: isDark, theme: theme),
                      const SizedBox(height: 6),
                      _DateTile(
                        date: _selectedDate,
                        isDark: isDark,
                        accentColor: accentColor,
                        onTap: _pickDate,
                      ),
                    ]),
                    const SizedBox(height: 14),

                    // ── Extra fields ───────────────────────
                    _FormCard(isDark: isDark, children: [
                      _SectionLabel(
                          label: 'Additional Info',
                          isDark: isDark,
                          theme: theme),
                      const SizedBox(height: 14),
                      // Lost → reward
                      if (_isLost) ...[
                        _FieldLabel(
                            label: 'Reward (optional)',
                            isDark: isDark,
                            theme: theme),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _rewardCtrl,
                          style: _inputStyle(isDark),
                          decoration: _inputDec(
                              hint: 'e.g. ₹500 reward',
                              icon: Icons.currency_rupee_rounded,
                              isDark: isDark),
                        ),
                        const SizedBox(height: 14),
                      ],
                      // Found → handover location
                      if (!_isLost) ...[
                        _FieldLabel(
                            label: 'Handover Location',
                            isDark: isDark,
                            theme: theme),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _handoverCtrl,
                          style: _inputStyle(isDark),
                          decoration: _inputDec(
                              hint: 'e.g. Library Helpdesk, Security Room',
                              icon: Icons.storefront_rounded,
                              isDark: isDark),
                        ),
                        const SizedBox(height: 14),
                      ],
                      _FieldLabel(
                          label: 'Contact (optional)',
                          isDark: isDark,
                          theme: theme),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _contactCtrl,
                        style: _inputStyle(isDark),
                        decoration: _inputDec(
                            hint: 'Phone or email',
                            icon: Icons.contact_phone_outlined,
                            isDark: isDark),
                      ),
                    ]),
                    const SizedBox(height: 28),

                    // ── Save button ────────────────────────
                    AppButton(
                      label: 'Save Changes',
                      icon: Icons.save_rounded,
                      onPressed: _isLoading ? null : _save,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 12),

                    // ── Delete button ──────────────────────
                    AppButton(
                      label: 'Delete Post',
                      icon: Icons.delete_outline_rounded,
                      variant: AppButtonVariant.danger,
                      onPressed: _deletePost,
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Deleted posts cannot be recovered.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.33),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Style helpers ─────────────────────────────────────────────────────────

  TextStyle _inputStyle(bool isDark) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
      );

  InputDecoration _inputDec({
    required String hint,
    required IconData icon,
    required bool isDark,
  }) =>
      InputDecoration(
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

// ─── Category grid ────────────────────────────────────────────────────────────

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selected,
    required this.accentColor,
    required this.isDark,
    required this.onSelected,
  });

  final List<Map<String, dynamic>> categories;
  final String selected;
  final Color accentColor;
  final bool isDark;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (_, i) {
        final cat = categories[i];
        final isSelected = selected == cat['label'];
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onSelected(cat['label'] as String);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isSelected
                  ? accentColor.withOpacity(isDark ? 0.18 : 0.10)
                  : isDark
                      ? AppColors.surface2Dark
                      : AppColors.surface2Light,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(
                color: isSelected
                    ? accentColor.withOpacity(0.50)
                    : isDark
                        ? AppColors.borderDark.withOpacity(0.5)
                        : AppColors.borderLight,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  cat['icon'] as IconData,
                  size: 22,
                  color: isSelected
                      ? accentColor
                      : isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiary,
                ),
                const SizedBox(height: 4),
                Text(
                  (cat['label'] as String),
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? accentColor
                        : isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Zone dropdown ────────────────────────────────────────────────────────────

class _ZoneDropdown extends StatelessWidget {
  const _ZoneDropdown({
    required this.selected,
    required this.isDark,
    required this.accentColor,
    required this.onChanged,
  });

  final String selected;
  final bool isDark;
  final Color accentColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selected,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
      ),
      dropdownColor:
          isDark ? AppColors.surface2Dark : AppColors.surfaceLight,
      decoration: InputDecoration(
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.location_on_rounded,
              size: 18,
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiary),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
      ),
      items: AppStrings.campusZones
          .map((z) => DropdownMenuItem(value: z, child: Text(z)))
          .toList(),
      onChanged: (v) {
        if (v != null) {
          HapticFeedback.selectionClick();
          onChanged(v);
        }
      },
    );
  }
}

// ─── Date tile ────────────────────────────────────────────────────────────────

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.date,
    required this.isDark,
    required this.accentColor,
    required this.onTap,
  });

  final DateTime date;
  final bool isDark;
  final Color accentColor;
  final VoidCallback onTap;

  String get _formatted =>
      '${date.day.toString().padLeft(2, '0')} / '
      '${date.month.toString().padLeft(2, '0')} / '
      '${date.year}';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isDark
                ? AppColors.borderDark.withOpacity(0.6)
                : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Icon(Icons.calendar_today_rounded,
                  size: 18,
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiary),
            ),
            Text(_formatted,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimary,
                )),
            const Spacer(),
            Icon(Icons.edit_calendar_rounded,
                size: 16, color: accentColor.withOpacity(0.55)),
          ],
        ),
      ),
    );
  }
}

// ─── Small reusable widgets ───────────────────────────────────────────────────

class _FormCard extends StatelessWidget {
  const _FormCard({required this.isDark, required this.children});
  final bool isDark;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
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
              color: Colors.black.withOpacity(isDark ? 0.12 : 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(
      {required this.label, required this.isDark, required this.theme});
  final String label;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
      );
}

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
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondary,
        ),
      );
}