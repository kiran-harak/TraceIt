
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../lost_items/data/dummy_lost_items.dart';
import '../../../found_items/data/dummy_found_items.dart';

// ─── Screen ───────────────────────────────────────────────────────────────────

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fadeAnim;

  // ── Computed stats ──────────────────────────────────────────────────────────

  late final int _totalLost;
  late final int _totalFound;
  late final int _totalResolved;
  late final int _activeLost;
  late final int _activeFound;
  late final double _resolutionRate;

  /// Category → {lost: n, found: n}
  late final Map<String, _CatStat> _categoryStats;

  /// Zone → post count
  late final List<MapEntry<String, int>> _zoneCounts;

  /// Last 7 days (day label → count)
  late final List<_DayStat> _weeklyStats;

  @override
  void initState() {
    super.initState();

    // KPIs
    _totalLost = DummyLostItems.all.length;
    _totalFound = DummyFoundItems.all.length;
    _totalResolved = DummyLostItems.all.where((i) => i.isResolved).length +
        DummyFoundItems.all.where((i) => i.isClaimed).length;
    _activeLost = DummyLostItems.all.where((i) => i.isActive).length;
    _activeFound = DummyFoundItems.all.where((i) => i.isUnclaimed).length;
    final total = _totalLost + _totalFound;
    _resolutionRate = total > 0 ? _totalResolved / total : 0.0;

    // Category stats
    final catMap = <String, _CatStat>{};
    for (final cat in AppStrings.itemCategories.where((c) => c != 'All')) {
      final lostCount =
          DummyLostItems.all.where((i) => i.category == cat).length;
      final foundCount =
          DummyFoundItems.all.where((i) => i.category == cat).length;
      if (lostCount + foundCount > 0) {
        catMap[cat] = _CatStat(lost: lostCount, found: foundCount);
      }
    }
    _categoryStats = catMap;

    // Zone stats (sum lost + found)
    final zoneMap = <String, int>{};
    for (final z in AppStrings.campusZones) {
      final lc = DummyLostItems.all.where((i) => i.location == z).length;
      final fc = DummyFoundItems.all.where((i) => i.location == z).length;
      if (lc + fc > 0) zoneMap[z] = lc + fc;
    }
    _zoneCounts = zoneMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Weekly sparkline (fake but deterministic)
    final now = DateTime.now();
    final rng = math.Random(7);
    _weeklyStats = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final label = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
          [day.weekday - 1];
      return _DayStat(label: label, count: rng.nextInt(6) + 1);
    });

    // Entry
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Campus Stats'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 5),
                const Text('Live',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    )),
              ],
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
              20, 8, 20, AppSizes.scrollBottomPadding),
          children: [
            // ── KPI cards ───────────────────────────────────
            _AnimatedSection(
              delay: 0,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(
                      label: 'Overview',
                      icon: Icons.dashboard_rounded,
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 12),
                  _KpiGrid(
                    totalLost: _totalLost,
                    totalFound: _totalFound,
                    totalResolved: _totalResolved,
                    activeLost: _activeLost,
                    isDark: isDark,
                    theme: theme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // ── Resolution rate donut ───────────────────────
            _AnimatedSection(
              delay: 80,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(
                      label: 'Resolution Rate',
                      icon: Icons.donut_large_rounded,
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 14),
                  _ResolutionDonut(
                    rate: _resolutionRate,
                    resolved: _totalResolved,
                    total: _totalLost + _totalFound,
                    isDark: isDark,
                    theme: theme,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // ── Weekly sparkline ───────────────────────────
            _AnimatedSection(
              delay: 140,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(
                      label: '7-Day Activity',
                      icon: Icons.show_chart_rounded,
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 14),
                  _WeeklySparkline(
                      stats: _weeklyStats, isDark: isDark, theme: theme),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // ── Category bar chart ─────────────────────────
            _AnimatedSection(
              delay: 200,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(
                      label: 'By Category',
                      icon: Icons.bar_chart_rounded,
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 14),
                  _CategoryChart(
                      stats: _categoryStats, isDark: isDark, theme: theme),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // ── Zone leaderboard ───────────────────────────
            _AnimatedSection(
              delay: 260,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(
                      label: 'Most Active Zones',
                      icon: Icons.location_on_rounded,
                      isDark: isDark,
                      theme: theme),
                  const SizedBox(height: 14),
                  _ZoneLeaderboard(
                      zones: _zoneCounts, isDark: isDark, theme: theme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── KPI grid ────────────────────────────────────────────────────────────────

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({
    required this.totalLost,
    required this.totalFound,
    required this.totalResolved,
    required this.activeLost,
    required this.isDark,
    required this.theme,
  });

  final int totalLost, totalFound, totalResolved, activeLost;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.55,
      children: [
        _KpiCard(
            value: '$totalLost',
            label: 'Total Lost',
            icon: Icons.search_rounded,
            color: AppColors.lostColor,
            isDark: isDark,
            theme: theme),
        _KpiCard(
            value: '$totalFound',
            label: 'Total Found',
            icon: Icons.check_circle_rounded,
            color: AppColors.foundColor,
            isDark: isDark,
            theme: theme),
        _KpiCard(
            value: '$totalResolved',
            label: 'Resolved',
            icon: Icons.handshake_rounded,
            color: AppColors.resolvedColor,
            isDark: isDark,
            theme: theme),
        _KpiCard(
            value: '$activeLost',
            label: 'Still Missing',
            icon: Icons.hourglass_top_rounded,
            color: AppColors.warning,
            isDark: isDark,
            theme: theme),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
    required this.theme,
  });

  final String value, label;
  final IconData icon;
  final Color color;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: color,
                    letterSpacing: -0.5,
                    height: 1,
                  )),
              const SizedBox(height: 3),
              Text(label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.50),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Resolution donut ─────────────────────────────────────────────────────────

class _ResolutionDonut extends StatefulWidget {
  const _ResolutionDonut({
    required this.rate,
    required this.resolved,
    required this.total,
    required this.isDark,
    required this.theme,
  });

  final double rate;
  final int resolved, total;
  final bool isDark;
  final ThemeData theme;

  @override
  State<_ResolutionDonut> createState() => _ResolutionDonutState();
}

class _ResolutionDonutState extends State<_ResolutionDonut>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    Future.delayed(const Duration(milliseconds: 120), _ctrl.forward);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: widget.isDark
              ? AppColors.borderDark.withOpacity(0.5)
              : AppColors.borderLight.withOpacity(0.7),
        ),
      ),
      child: Row(
        children: [
          // Donut
          SizedBox(
            width: 110,
            height: 110,
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => CustomPaint(
                painter: _DonutPainter(
                  progress: widget.rate * _anim.value,
                  isDark: widget.isDark,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(widget.rate * _anim.value * 100).round()}%',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.resolvedColor,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text('rate',
                          style: widget.theme.textTheme.labelSmall
                              ?.copyWith(
                            color: widget.theme.colorScheme.onSurface
                                .withOpacity(0.45),
                          )),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 24),
          // Legend
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendRow(
                    color: AppColors.resolvedColor,
                    label: 'Resolved',
                    value: widget.resolved,
                    theme: widget.theme),
                const SizedBox(height: 12),
                _LegendRow(
                    color: widget.isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                    label: 'Still Active',
                    value: widget.total - widget.resolved,
                    theme: widget.theme),
                const SizedBox(height: 12),
                _LegendRow(
                    color: AppColors.primary,
                    label: 'Total Posts',
                    value: widget.total,
                    theme: widget.theme),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
    required this.theme,
  });

  final Color color;
  final String label;
  final int value;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(
            child: Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600))),
        Text('$value',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            )),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.progress, required this.isDark});
  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 12;
    const strokeW = 14.0;

    // Track
    canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..color = (isDark ? AppColors.borderDark : AppColors.borderLight)
              .withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW);

    // Progress arc
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = AppColors.resolvedColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.progress != progress;
}

// ─── Weekly sparkline ─────────────────────────────────────────────────────────

class _WeeklySparkline extends StatefulWidget {
  const _WeeklySparkline(
      {required this.stats, required this.isDark, required this.theme});
  final List<_DayStat> stats;
  final bool isDark;
  final ThemeData theme;

  @override
  State<_WeeklySparkline> createState() => _WeeklySparklineState();
}

class _WeeklySparklineState extends State<_WeeklySparkline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    Future.delayed(const Duration(milliseconds: 200), _ctrl.forward);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxCount =
        widget.stats.map((s) => s.count).reduce(math.max).toDouble();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: widget.isDark
              ? AppColors.borderDark.withOpacity(0.5)
              : AppColors.borderLight.withOpacity(0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New posts per day',
              style: widget.theme.textTheme.bodySmall?.copyWith(
                color: widget.theme.colorScheme.onSurface.withOpacity(0.45),
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: widget.stats.map((s) {
                  final barH = (s.count / maxCount) * 70 * _anim.value;
                  final isToday =
                      s == widget.stats.last;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 100),
                        width: 28,
                        height: barH.clamp(4, 70),
                        decoration: BoxDecoration(
                          color: isToday
                              ? AppColors.primary
                              : AppColors.primary.withOpacity(
                                  widget.isDark ? 0.25 : 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(s.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isToday
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: isToday
                                ? AppColors.primary
                                : widget.theme.colorScheme.onSurface
                                    .withOpacity(0.40),
                          )),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Category chart ───────────────────────────────────────────────────────────

class _CategoryChart extends StatefulWidget {
  const _CategoryChart(
      {required this.stats, required this.isDark, required this.theme});
  final Map<String, _CatStat> stats;
  final bool isDark;
  final ThemeData theme;

  @override
  State<_CategoryChart> createState() => _CategoryChartState();
}

class _CategoryChartState extends State<_CategoryChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    Future.delayed(const Duration(milliseconds: 280), _ctrl.forward);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sorted = widget.stats.entries.toList()
      ..sort((a, b) =>
          (b.value.lost + b.value.found).compareTo(a.value.lost + a.value.found));
    final maxTotal = sorted.isEmpty
        ? 1
        : sorted.first.value.lost + sorted.first.value.found;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: widget.isDark
              ? AppColors.borderDark.withOpacity(0.5)
              : AppColors.borderLight.withOpacity(0.7),
        ),
      ),
      child: Column(
        children: [
          // Legend
          Row(
            children: [
              _ChipLegend(
                  color: AppColors.lostColor, label: 'Lost', isDark: widget.isDark),
              const SizedBox(width: 16),
              _ChipLegend(
                  color: AppColors.foundColor,
                  label: 'Found',
                  isDark: widget.isDark),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _anim,
            builder: (_, __) => Column(
              children: sorted.take(7).map((e) {
                final total = e.value.lost + e.value.found;
                final lostW = maxTotal > 0
                    ? (e.value.lost / maxTotal) * _anim.value
                    : 0.0;
                final foundW = maxTotal > 0
                    ? (e.value.found / maxTotal) * _anim.value
                    : 0.0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 84,
                        child: Text(e.key,
                            style: widget.theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Stack(
                          children: [
                            // Lost bar
                            FractionallySizedBox(
                              widthFactor: lostW.clamp(0.0, 1.0),
                              child: Container(
                                height: 14,
                                decoration: BoxDecoration(
                                  color: AppColors.lostColor.withOpacity(0.8),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            // Found bar (stacked offset)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: FractionallySizedBox(
                                widthFactor: foundW.clamp(0.0, 1.0),
                                child: Container(
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.foundColor.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 24,
                        child: Text('$total',
                            textAlign: TextAlign.right,
                            style: widget.theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: widget.theme.colorScheme.onSurface
                                  .withOpacity(0.55),
                            )),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipLegend extends StatelessWidget {
  const _ChipLegend(
      {required this.color, required this.label, required this.isDark});
  final Color color;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary)),
        ],
      );
}

// ─── Zone leaderboard ─────────────────────────────────────────────────────────

class _ZoneLeaderboard extends StatefulWidget {
  const _ZoneLeaderboard(
      {required this.zones, required this.isDark, required this.theme});
  final List<MapEntry<String, int>> zones;
  final bool isDark;
  final ThemeData theme;

  @override
  State<_ZoneLeaderboard> createState() => _ZoneLeaderboardState();
}

class _ZoneLeaderboardState extends State<_ZoneLeaderboard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    Future.delayed(const Duration(milliseconds: 360), _ctrl.forward);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final max =
        widget.zones.isEmpty ? 1 : widget.zones.first.value.toDouble();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: widget.isDark
              ? AppColors.borderDark.withOpacity(0.5)
              : AppColors.borderLight.withOpacity(0.7),
        ),
      ),
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => Column(
          children: widget.zones.take(8).toList().asMap().entries.map((e) {
            final rank = e.key + 1;
            final zone = e.value.key;
            final count = e.value.value;
            final barW = (count / max) * _anim.value;
            final rankColor = rank == 1
                ? AppColors.warning
                : rank == 2
                    ? AppColors.textSecondary
                    : rank == 3
                        ? AppColors.lostColor
                        : AppColors.primary;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text('#$rank',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: rankColor,
                        )),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 96,
                    child: Text(zone,
                        style: widget.theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: barW.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: AppColors.primary.withOpacity(
                            widget.isDark ? 0.12 : 0.08),
                        valueColor:
                            AlwaysStoppedAnimation<Color>(rankColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('$count',
                      style: widget.theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: rankColor,
                      )),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.label,
    required this.icon,
    required this.isDark,
    required this.theme,
  });
  final String label;
  final IconData icon;
  final bool isDark;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon,
              size: 16,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondary),
          const SizedBox(width: 7),
          Text(label,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)),
        ],
      );
}

// ─── Animated section wrapper ─────────────────────────────────────────────────

class _AnimatedSection extends StatefulWidget {
  const _AnimatedSection({required this.child, required this.delay});
  final Widget child;
  final int delay;

  @override
  State<_AnimatedSection> createState() => _AnimatedSectionState();
}

class _AnimatedSectionState extends State<_AnimatedSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _fade,
        child: SlideTransition(position: _slide, child: widget.child),
      );
}

// ─── Data models ──────────────────────────────────────────────────────────────

class _CatStat {
  const _CatStat({required this.lost, required this.found});
  final int lost;
  final int found;
}

class _DayStat {
  const _DayStat({required this.label, required this.count});
  final String label;
  final int count;
}