import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../lost_items/data/dummy_lost_items.dart';
import '../../../found_items/data/dummy_found_items.dart';
import '../../../lost_items/domain/lost_item_model.dart';
import '../../../found_items/domain/found_item_model.dart';
import '../../../lost_items/presentation/screens/lost_item_detail_screen.dart';
import '../../../found_items/presentation/screens/found_item_detail_screen.dart';

// ─── Zone definition ──────────────────────────────────────────────────────────

class _ZoneDef {
  const _ZoneDef({
    required this.name,
    required this.icon,
    required this.gridRow,
    required this.gridCol,
    this.rowSpan = 1,
    this.colSpan = 1,
  });

  final String name;
  final IconData icon;
  final int gridRow;   // 0-indexed
  final int gridCol;   // 0-indexed
  final int rowSpan;
  final int colSpan;
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class CampusMapScreen extends StatefulWidget {
  const CampusMapScreen({super.key});

  @override
  State<CampusMapScreen> createState() => _CampusMapScreenState();
}

class _CampusMapScreenState extends State<CampusMapScreen>
    with TickerProviderStateMixin {
  // ── Selected zone ──────────────────────────────────────────────────────────
  String? _selectedZone;

  // ── Panel animation ────────────────────────────────────────────────────────
  late final AnimationController _panelCtrl;
  late final Animation<Offset> _panelSlide;
  late final Animation<double> _panelFade;

  // ── Zone pulse animation ────────────────────────────────────────────────────
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  // ── Entry animation ────────────────────────────────────────────────────────
  late final AnimationController _entryCtrl;
  late final Animation<double> _entryFade;

  // ── Campus layout (4 cols × 4 rows) ───────────────────────────────────────
  //
  //  Col:     0           1              2            3
  //  Row 0: Lake Area  Sports Ground  Sports(cont.) Hostel
  //  Row 1: Library    Seminar Hall   SPJIMR Mess  SPJIMR(cont.)
  //  Row 2: Workshop   ClassroomBlock ClassroomBlk  Canteen
  //  Row 3: Admin Blk  Main Gate      Parking Lot  Parking(cont.)

  static const _zones = [
    _ZoneDef(name: 'Lake Area',       icon: Icons.water_rounded,            gridRow: 0, gridCol: 0),
    _ZoneDef(name: 'Sports Ground',   icon: Icons.sports_soccer_rounded,    gridRow: 0, gridCol: 1, colSpan: 2),
    _ZoneDef(name: 'Hostel',          icon: Icons.apartment_rounded,        gridRow: 0, gridCol: 3),
    _ZoneDef(name: 'Library',         icon: Icons.local_library_outlined,   gridRow: 1, gridCol: 0),
    _ZoneDef(name: 'Seminar Hall',    icon: Icons.meeting_room_rounded,     gridRow: 1, gridCol: 1),
    _ZoneDef(name: 'SPJIMR Mess',     icon: Icons.dining_rounded,           gridRow: 1, gridCol: 2, colSpan: 2),
    _ZoneDef(name: 'Workshop',        icon: Icons.construction_rounded,     gridRow: 2, gridCol: 0),
    _ZoneDef(name: 'Classroom Block', icon: Icons.school_outlined,          gridRow: 2, gridCol: 1, colSpan: 2),
    _ZoneDef(name: 'Canteen',         icon: Icons.restaurant_rounded,       gridRow: 2, gridCol: 3),
    _ZoneDef(name: 'Admin Block',     icon: Icons.business_rounded,         gridRow: 3, gridCol: 0),
    _ZoneDef(name: 'Main Gate',       icon: Icons.door_front_door_outlined, gridRow: 3, gridCol: 1),
    _ZoneDef(name: 'Parking Lot',     icon: Icons.local_parking_rounded,    gridRow: 3, gridCol: 2, colSpan: 2),
  ];

  // ── Pre-computed stats ─────────────────────────────────────────────────────
  late final Map<String, int> _lostCounts;
  late final Map<String, int> _foundCounts;

  @override
  void initState() {
    super.initState();

    // Compute zone stats
    _lostCounts = {
      for (final z in AppStrings.campusZones)
        z: DummyLostItems.all.where((i) => i.location == z).length,
    };
    _foundCounts = {
      for (final z in AppStrings.campusZones)
        z: DummyFoundItems.all.where((i) => i.location == z).length,
    };

    // Panel
    _panelCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 360));
    _panelSlide = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _panelCtrl, curve: Curves.easeOutCubic));
    _panelFade = CurvedAnimation(parent: _panelCtrl, curve: Curves.easeOut);

    // Pulse
    _pulseCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900),
        lowerBound: 0.97,
        upperBound: 1.03)
      ..repeat(reverse: true);
    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut);

    // Entry
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _entryFade =
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _panelCtrl.dispose();
    _pulseCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Zone selection ─────────────────────────────────────────────────────────

  void _selectZone(String zone) {
    HapticFeedback.mediumImpact();
    if (_selectedZone == zone) {
      setState(() => _selectedZone = null);
      _panelCtrl.reverse();
    } else {
      setState(() => _selectedZone = zone);
      if (_panelCtrl.isCompleted) {
        _panelCtrl
          ..reverse()
          ..forward();
      } else {
        _panelCtrl.forward();
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Campus Map'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_selectedZone != null)
            TextButton(
              onPressed: () {
                setState(() => _selectedZone = null);
                _panelCtrl.reverse();
              },
              child: const Text('Clear'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: FadeTransition(
        opacity: _entryFade,
        child: Column(
          children: [
            // ── Legend ─────────────────────────────────
            _Legend(isDark: isDark),

            // ── Map ────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 3.0,
                  child: _CampusGrid(
                    zones: _zones,
                    selectedZone: _selectedZone,
                    lostCounts: _lostCounts,
                    foundCounts: _foundCounts,
                    pulseAnim: _pulseAnim,
                    isDark: isDark,
                    onZoneTap: _selectZone,
                  ),
                ),
              ),
            ),

            // ── Bottom panel ───────────────────────────
            SlideTransition(
              position: _panelSlide,
              child: FadeTransition(
                opacity: _panelFade,
                child: _selectedZone != null
                    ? _ZonePanel(
                        zone: _selectedZone!,
                        lostItems: DummyLostItems.all
                            .where((i) => i.location == _selectedZone)
                            .toList(),
                        foundItems: DummyFoundItems.all
                            .where((i) => i.location == _selectedZone)
                            .toList(),
                        isDark: isDark,
                        theme: theme,
                        onNavigateLost: (item) => Navigator.push(
                          context,
                          _slideRoute(LostItemDetailScreen(item: item)),
                        ),
                        onNavigateFound: (item) => Navigator.push(
                          context,
                          _slideRoute(FoundItemDetailScreen(item: item)),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Route _slideRoute(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 300),
      );
}

// ─── Campus grid ──────────────────────────────────────────────────────────────

class _CampusGrid extends StatelessWidget {
  const _CampusGrid({
    required this.zones,
    required this.selectedZone,
    required this.lostCounts,
    required this.foundCounts,
    required this.pulseAnim,
    required this.isDark,
    required this.onZoneTap,
  });

  final List<_ZoneDef> zones;
  final String? selectedZone;
  final Map<String, int> lostCounts;
  final Map<String, int> foundCounts;
  final Animation<double> pulseAnim;
  final bool isDark;
  final ValueChanged<String> onZoneTap;

  static const int _cols = 4;
  static const int _rows = 4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final cellW = constraints.maxWidth / _cols;
        final cellH = (constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : cellW * _rows) /
            _rows;

        return SizedBox(
          width: constraints.maxWidth,
          height: cellH * _rows,
          child: Stack(
            children: [
              // Grid background
              ...List.generate(_rows, (r) {
                return List.generate(_cols, (c) {
                  return Positioned(
                    left: c * cellW,
                    top: r * cellH,
                    width: cellW,
                    height: cellH,
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.surface2Dark
                            : AppColors.surface2Light,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isDark
                              ? AppColors.borderDark.withOpacity(0.3)
                              : AppColors.borderLight.withOpacity(0.5),
                        ),
                      ),
                    ),
                  );
                });
              }).expand((e) => e),

              // Zone blocks
              ...zones.map((zone) {
                final isSelected = selectedZone == zone.name;
                final lostN = lostCounts[zone.name] ?? 0;
                final foundN = foundCounts[zone.name] ?? 0;
                final totalN = lostN + foundN;
                final hasItems = totalN > 0;

                final left = zone.gridCol * cellW;
                final top = zone.gridRow * cellH;
                final width = cellW * zone.colSpan;
                final height = cellH * zone.rowSpan;

                // Zone color
                final Color zoneColor;
                if (!hasItems) {
                  zoneColor = isDark
                      ? AppColors.surface2Dark
                      : AppColors.surfaceLight;
                } else if (lostN > foundN) {
                  zoneColor = AppColors.lostColor;
                } else if (foundN > lostN) {
                  zoneColor = AppColors.foundColor;
                } else {
                  zoneColor = AppColors.primary;
                }

                return Positioned(
                  left: left + 3,
                  top: top + 3,
                  width: width - 6,
                  height: height - 6,
                  child: isSelected
                      ? ScaleTransition(
                          scale: pulseAnim,
                          child: _ZoneBlock(
                            zone: zone,
                            isSelected: isSelected,
                            hasItems: hasItems,
                            lostN: lostN,
                            foundN: foundN,
                            zoneColor: zoneColor,
                            isDark: isDark,
                            onTap: () => onZoneTap(zone.name),
                          ),
                        )
                      : _ZoneBlock(
                          zone: zone,
                          isSelected: isSelected,
                          hasItems: hasItems,
                          lostN: lostN,
                          foundN: foundN,
                          zoneColor: zoneColor,
                          isDark: isDark,
                          onTap: () => onZoneTap(zone.name),
                        ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// ─── Zone block ───────────────────────────────────────────────────────────────

class _ZoneBlock extends StatelessWidget {
  const _ZoneBlock({
    required this.zone,
    required this.isSelected,
    required this.hasItems,
    required this.lostN,
    required this.foundN,
    required this.zoneColor,
    required this.isDark,
    required this.onTap,
  });

  final _ZoneDef zone;
  final bool isSelected;
  final bool hasItems;
  final int lostN, foundN;
  final Color zoneColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isSelected
              ? zoneColor.withOpacity(isDark ? 0.32 : 0.20)
              : hasItems
                  ? zoneColor.withOpacity(isDark ? 0.18 : 0.10)
                  : isDark
                      ? AppColors.surfaceDark
                      : AppColors.surface2Light,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: isSelected
                ? zoneColor.withOpacity(0.75)
                : hasItems
                    ? zoneColor.withOpacity(isDark ? 0.35 : 0.25)
                    : isDark
                        ? AppColors.borderDark.withOpacity(0.40)
                        : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: zoneColor.withOpacity(0.30),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Content
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    zone.icon,
                    size: 18,
                    color: isSelected
                        ? zoneColor
                        : hasItems
                            ? zoneColor.withOpacity(0.7)
                            : isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiary,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    zone.name,
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: isSelected
                          ? zoneColor
                          : isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimary,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Count badges (top-right)
            if (hasItems)
              Positioned(
                top: 4,
                right: 4,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (lostN > 0)
                      _MiniBadge(count: lostN, color: AppColors.lostColor),
                    if (foundN > 0) ...[
                      const SizedBox(width: 2),
                      _MiniBadge(count: foundN, color: AppColors.foundColor),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.count, required this.color});
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        ),
        child: Text(
          '$count',
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      );
}

// ─── Legend ───────────────────────────────────────────────────────────────────

class _Legend extends StatelessWidget {
  const _Legend({required this.isDark});
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          _LegendDot(color: AppColors.lostColor, label: 'More Lost'),
          const SizedBox(width: 14),
          _LegendDot(color: AppColors.foundColor, label: 'More Found'),
          const SizedBox(width: 14),
          _LegendDot(color: AppColors.primary, label: 'Equal'),
          const Spacer(),
          Row(
            children: [
              Icon(Icons.pinch_rounded,
                  size: 13,
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiary),
              const SizedBox(width: 4),
              Text('Pinch to zoom',
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark
                        ? AppColors.textTertiaryDark
                        : AppColors.textTertiary,
                    fontWeight: FontWeight.w500,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      );
}

// ─── Zone panel ───────────────────────────────────────────────────────────────

class _ZonePanel extends StatelessWidget {
  const _ZonePanel({
    required this.zone,
    required this.lostItems,
    required this.foundItems,
    required this.isDark,
    required this.theme,
    required this.onNavigateLost,
    required this.onNavigateFound,
  });

  final String zone;
  final List<LostItem> lostItems;
  final List<FoundItem> foundItems;
  final bool isDark;
  final ThemeData theme;
  final ValueChanged<LostItem> onNavigateLost;
  final ValueChanged<FoundItem> onNavigateFound;

  @override
  Widget build(BuildContext context) {
    final totalN = lostItems.length + foundItems.length;

    return Container(
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl2)),
        border: Border(
          top: BorderSide(
              color: isDark ? AppColors.dividerDark : AppColors.dividerLight),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.borderDark
                      : AppColors.borderLight,
                  borderRadius:
                      BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
            ),
          ),
          // Title row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(zone,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      Text(
                        totalN == 0
                            ? 'No items reported here'
                            : '$totalN item${totalN > 1 ? 's' : ''} reported',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.50),
                        ),
                      ),
                    ],
                  ),
                ),
                // Mini stat pills
                if (lostItems.isNotEmpty)
                  _StatPill(
                      count: lostItems.length,
                      label: 'Lost',
                      color: AppColors.lostColor),
                if (foundItems.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _StatPill(
                      count: foundItems.length,
                      label: 'Found',
                      color: AppColors.foundColor),
                ],
              ],
            ),
          ),

          // Items scroll
          if (totalN == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Text(
                'Be the first to report a lost or found item here.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.40),
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            Expanded(
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                physics: const BouncingScrollPhysics(),
                children: [
                  ...lostItems.map((item) => _ItemMiniCard(
                        title: item.title,
                        category: item.category,
                        timeAgo: item.timeAgo,
                        icon: item.icon,
                        color: AppColors.lostColor,
                        badgeLabel: 'Lost',
                        isDark: isDark,
                        theme: theme,
                        onTap: () => onNavigateLost(item),
                      )),
                  ...foundItems.map((item) => _ItemMiniCard(
                        title: item.title,
                        category: item.category,
                        timeAgo: item.timeAgo,
                        icon: item.icon,
                        color: AppColors.foundColor,
                        badgeLabel: 'Found',
                        isDark: isDark,
                        theme: theme,
                        onTap: () => onNavigateFound(item),
                      )),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill(
      {required this.count, required this.label, required this.color});
  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Text(
          '$count $label',
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w800, color: color),
        ),
      );
}

// ─── Item mini card ───────────────────────────────────────────────────────────

class _ItemMiniCard extends StatelessWidget {
  const _ItemMiniCard({
    required this.title,
    required this.category,
    required this.timeAgo,
    required this.icon,
    required this.color,
    required this.badgeLabel,
    required this.isDark,
    required this.theme,
    required this.onTap,
  });

  final String title, category, timeAgo, badgeLabel;
  final IconData icon;
  final Color color;
  final bool isDark;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surface2Dark : AppColors.surface2Light,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(
            color: color.withOpacity(0.20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 15, color: color),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.10),
                    borderRadius:
                        BorderRadius.circular(AppSizes.radiusFull),
                  ),
                  child: Text(badgeLabel,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: color,
                      )),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(title,
                style: theme.textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(category,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.45),
                )),
            const SizedBox(height: 2),
            Text(timeAgo,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.35),
                  fontSize: 9,
                )),
          ],
        ),
      ),
    );
  }
}