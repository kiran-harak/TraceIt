import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../lost_items/data/dummy_lost_items.dart';
import '../../../lost_items/domain/lost_item_model.dart';
import '../../../lost_items/presentation/screens/lost_item_detail_screen.dart';
import '../../../lost_items/presentation/widgets/lost_item_card.dart';
import '../../../found_items/data/dummy_found_items.dart';
import '../../../found_items/domain/found_item_model.dart';
import '../../../found_items/presentation/screens/found_item_detail_screen.dart';
import '../../../found_items/presentation/widgets/found_item_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _ctrl   = TextEditingController();
  final FocusNode             _focus  = FocusNode();
  late final TabController    _tabs;

  String _query          = '';
  String _selectedCat    = 'All';
  final List<String> _recentSearches = ['iPhone 14', 'Blue Backpack', 'ID Card'];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _ctrl.addListener(() => setState(() => _query = _ctrl.text));
    // Auto-focus after frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    _tabs.dispose();
    super.dispose();
  }

  // ── Filter logic ──────────────────────────────────────────────────────────
  bool _matchesQuery(String q, List<String> fields) {
    final lq = q.toLowerCase().trim();
    if (lq.isEmpty) return true;
    return fields.any((f) => f.toLowerCase().contains(lq));
  }

  List<LostItem> get _filteredLost {
    final items = DummyLostItems.all.where((item) {
      final matchesQ = _matchesQuery(
          _query, [item.title, item.description, item.location, item.category]);
      final matchesCat =
          _selectedCat == 'All' || item.category == _selectedCat;
      return matchesQ && matchesCat;
    }).toList();
    return items;
  }

  List<FoundItem> get _filteredFound {
    final items = DummyFoundItems.all.where((item) {
      final matchesQ = _matchesQuery(
          _query, [item.title, item.description, item.location, item.category]);
      final matchesCat =
          _selectedCat == 'All' || item.category == _selectedCat;
      return matchesQ && matchesCat;
    }).toList();
    return items;
  }

  List<dynamic> get _filteredAll =>
      [..._filteredLost, ..._filteredFound];

  int get _allCount   => _filteredAll.length;
  int get _lostCount  => _filteredLost.length;
  int get _foundCount => _filteredFound.length;

  // ── Navigation ────────────────────────────────────────────────────────────
  void _goLostDetail(LostItem item) => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => LostItemDetailScreen(item: item),
          transitionsBuilder: (_, a, __, child) => SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(1, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );

  void _goFoundDetail(FoundItem item) => Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => FoundItemDetailScreen(item: item),
          transitionsBuilder: (_, a, __, child) => SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(1, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );

  void _addRecent(String q) {
    final trimmed = q.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _recentSearches.remove(trimmed);
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > 6) _recentSearches.removeLast();
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSearching = _query.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: _SearchBar(
          ctrl: _ctrl, focusNode: _focus, isDark: isDark,
          onSubmitted: _addRecent,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(84),
          child: Column(
            children: [
              // Category chips
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  itemCount: AppStrings.itemCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = AppStrings.itemCategories[i];
                    final sel = _selectedCat == cat;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedCat = cat);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppColors.primary.withOpacity(0.12)
                              : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                          border: Border.all(
                            color: sel
                                ? AppColors.primary
                                : (isDark
                                    ? AppColors.borderDark
                                    : AppColors.borderLight),
                            width: sel ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: sel
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: sel
                                  ? AppColors.primary
                                  : (isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondary)),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              // Tab bar
              if (isSearching)
                TabBar(
                  controller: _tabs,
                  labelColor: isDark
                      ? AppColors.primaryLight
                      : AppColors.primary,
                  unselectedLabelColor: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiary,
                  indicatorColor: isDark
                      ? AppColors.primaryLight
                      : AppColors.primary,
                  indicatorWeight: 2,
                  labelStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700),
                  unselectedLabelStyle: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w500),
                  tabs: [
                    Tab(text: 'All ($_allCount)'),
                    Tab(text: 'Lost ($_lostCount)'),
                    Tab(text: 'Found ($_foundCount)'),
                  ],
                )
              else
                const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: isSearching ? _ResultsView(
        tabs:         _tabs,
        filteredLost: _filteredLost,
        filteredFound: _filteredFound,
        filteredAll:  _filteredAll,
        isDark:       isDark,
      ) : _IdleView(
        isDark:        isDark,
        recentSearches: _recentSearches,
        onRecentTap: (s) {
          _ctrl.text = s;
          _ctrl.selection = TextSelection.fromPosition(
              TextPosition(offset: s.length));
          setState(() => _query = s);
        },
        onClearRecent: (s) =>
            setState(() => _recentSearches.remove(s)),
        onClearAll: () =>
            setState(() => _recentSearches.clear()),
      ),
    );
  }
}

// ── Search bar widget ──────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.ctrl,
    required this.focusNode,
    required this.isDark,
    required this.onSubmitted,
  });
  final TextEditingController ctrl;
  final FocusNode focusNode;
  final bool isDark;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(
            color: isDark
                ? AppColors.borderDark.withOpacity(0.6)
                : AppColors.borderLight.withOpacity(0.8)),
      ),
      child: TextField(
        controller: ctrl,
        focusNode: focusNode,
        textInputAction: TextInputAction.search,
        onSubmitted: onSubmitted,
        style: TextStyle(
            fontSize: 14,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: AppStrings.searchGlobalHint,
          hintStyle: TextStyle(
              fontSize: 13,
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiary),
          prefixIcon: Icon(Icons.search_rounded,
              size: 18,
              color: isDark
                  ? AppColors.textTertiaryDark
                  : AppColors.textTertiary),
          prefixIconConstraints: const BoxConstraints(minWidth: 40),
          suffixIcon: ctrl.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear_rounded,
                      size: 16,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiary),
                  onPressed: ctrl.clear,
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        ),
      ),
    );
  }
}

// ── Idle (no query) view ───────────────────────────────────────────────────
class _IdleView extends StatelessWidget {
  const _IdleView({
    required this.isDark,
    required this.recentSearches,
    required this.onRecentTap,
    required this.onClearRecent,
    required this.onClearAll,
  });
  final bool isDark;
  final List<String> recentSearches;
  final ValueChanged<String> onRecentTap;
  final ValueChanged<String> onClearRecent;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(
          top: AppSizes.lg, bottom: AppSizes.scrollBottomPadding),
      children: [
        if (recentSearches.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 16, 10),
            child: Row(
              children: [
                Text(
                  'Recent Searches',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimary),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onClearAll,
                  child: Text(
                    'Clear all',
                    style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.primaryLight
                            : AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          ...recentSearches.map((s) => ListTile(
                dense: true,
                leading: Icon(Icons.history_rounded,
                    size: 18,
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiary),
                title: Text(s,
                    style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimary)),
                trailing: IconButton(
                  icon: Icon(Icons.close_rounded,
                      size: 14,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiary),
                  onPressed: () => onClearRecent(s),
                ),
                onTap: () => onRecentTap(s),
              )),
          const SizedBox(height: AppSizes.xl),
        ],
        // Browse Categories
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            'Browse Categories',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppStrings.itemCategories
                .where((c) => c != 'All')
                .map((cat) => GestureDetector(
                      onTap: () {},
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.surface2Dark
                              : AppColors.surface2Light,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                          border: Border.all(
                              color: isDark
                                  ? AppColors.borderDark.withOpacity(0.5)
                                  : AppColors.borderLight.withOpacity(0.7)),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}

// ── Results view ───────────────────────────────────────────────────────────
class _ResultsView extends StatelessWidget {
  const _ResultsView({
    required this.tabs,
    required this.filteredLost,
    required this.filteredFound,
    required this.filteredAll,
    required this.isDark,
  });
  final TabController tabs;
  final List<LostItem>  filteredLost;
  final List<FoundItem> filteredFound;
  final List<dynamic>   filteredAll;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return TabBarView(
      controller: tabs,
      children: [
        _ItemList(
          lostItems: filteredLost, foundItems: filteredFound,
          isDark: isDark,
        ),
        _ItemList(
          lostItems: filteredLost, foundItems: const [],
          isDark: isDark,
        ),
        _ItemList(
          lostItems: const [], foundItems: filteredFound,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _ItemList extends StatelessWidget {
  const _ItemList({
    required this.lostItems,
    required this.foundItems,
    required this.isDark,
  });
  final List<LostItem>  lostItems;
  final List<FoundItem> foundItems;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (lostItems.isEmpty && foundItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.xl5),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.search_off_rounded,
                size: AppSizes.iconXl3,
                color: (isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiary)
                    .withOpacity(0.4)),
            const SizedBox(height: AppSizes.lg),
            Text(AppStrings.noResults,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimary)),
            const SizedBox(height: AppSizes.sm),
            Text(AppStrings.noResultsSub,
                style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondary),
                textAlign: TextAlign.center),
          ]),
        ),
      );
    }
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(
          top: AppSizes.sm, bottom: AppSizes.scrollBottomPadding),
      children: [
        ...lostItems.map(
            (item) => LostItemCard(item: item)),
        ...foundItems.map(
            (item) => FoundItemCard(item: item)),
      ],
    );
  }
}