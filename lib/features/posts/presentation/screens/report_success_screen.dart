
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';

// ─── Args ─────────────────────────────────────────────────────────────────────

enum ReportType { lost, found }

class ReportSuccessArgs {
  const ReportSuccessArgs({
    required this.type,
    required this.title,
    required this.category,
    required this.zone,
  });
  final ReportType type;
  final String title;
  final String category;
  final String zone;
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class ReportSuccessScreen extends StatefulWidget {
  const ReportSuccessScreen({super.key, required this.args});
  final ReportSuccessArgs args;

  @override
  State<ReportSuccessScreen> createState() => _ReportSuccessScreenState();
}

class _ReportSuccessScreenState extends State<ReportSuccessScreen>
    with TickerProviderStateMixin {

  // Ring draw animation
  late final AnimationController _ringCtrl;
  late final Animation<double>   _ringAnim;

  // Content fade-in
  late final AnimationController _contentCtrl;
  late final Animation<double>   _fadeAnim;
  late final Animation<Offset>   _slideAnim;

  // Confetti
  late final AnimationController _confettiCtrl;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();

    // Ring
    _ringCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _ringAnim = CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOutCubic);

    // Content
    _contentCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim  = CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08), end: Offset.zero,
    ).animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOutCubic));

    // Confetti
    _confettiCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200));
    _particles = _generateParticles();

    // Sequence
    HapticFeedback.heavyImpact();
    _ringCtrl.forward().then((_) {
      HapticFeedback.mediumImpact();
      _contentCtrl.forward();
      _confettiCtrl.forward();
    });
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _contentCtrl.dispose();
    _confettiCtrl.dispose();
    super.dispose();
  }

  List<_Particle> _generateParticles() {
    final rng = math.Random(42);
    final accentColor = widget.args.type == ReportType.lost
        ? AppColors.lostColor : AppColors.foundColor;
    final colors = [
      accentColor, AppColors.primary, AppColors.resolvedColor,
      AppColors.warning, AppColors.success, AppColors.info,
      Colors.pinkAccent, Colors.orangeAccent,
    ];
    return List.generate(60, (_) => _Particle(
      x: rng.nextDouble(),
      delay: rng.nextDouble() * 0.4,
      speed: 0.5 + rng.nextDouble() * 0.5,
      size: 4 + rng.nextDouble() * 7,
      color: colors[rng.nextInt(colors.length)],
      angle: rng.nextDouble() * 2 * math.pi,
      spin: (rng.nextDouble() - 0.5) * 6,
      isCircle: rng.nextBool(),
    ));
  }

  // ── Type theming ──────────────────────────────────────────────────────────

  Color get _accentColor => widget.args.type == ReportType.lost
      ? AppColors.lostColor : AppColors.foundColor;

  List<Color> get _gradient => widget.args.type == ReportType.lost
      ? AppColors.lostGradient : AppColors.foundGradient;

  String get _headline => widget.args.type == ReportType.lost
      ? 'Post Published!' : 'Thank you!';

  String get _subline => widget.args.type == ReportType.lost
      ? 'Your lost item report is now live on the SPIT campus feed.'
      : 'Your found item report is now live. Someone is looking for this!';

  // ── Next steps ────────────────────────────────────────────────────────────

  List<_NextStep> get _steps => widget.args.type == ReportType.lost
      ? const [
          _NextStep(
            icon: Icons.notifications_active_rounded,
            color: AppColors.primary,
            title: 'We\'ll notify you',
            desc: 'If a found item matches your report, you\'ll get an instant alert.',
          ),
          _NextStep(
            icon: Icons.people_rounded,
            color: AppColors.lostColor,
            title: 'Community sees your post',
            desc: 'All SPIT students and faculty can now see your report.',
          ),
          _NextStep(
            icon: Icons.check_circle_rounded,
            color: AppColors.success,
            title: 'Mark resolved when found',
            desc: 'Once your item is returned, mark the post as resolved.',
          ),
        ]
      : const [
          _NextStep(
            icon: Icons.search_rounded,
            color: AppColors.primary,
            title: 'Owner will be notified',
            desc: 'If someone has a matching lost report, they\'ll be alerted.',
          ),
          _NextStep(
            icon: Icons.handshake_rounded,
            color: AppColors.foundColor,
            title: 'Expect a claim request',
            desc: 'The owner can submit a claim with proof of ownership.',
          ),
          _NextStep(
            icon: Icons.volunteer_activism_rounded,
            color: AppColors.success,
            title: 'Mark claimed on handover',
            desc: 'Once you\'ve returned the item, mark it as claimed.',
          ),
        ];

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Confetti layer
          AnimatedBuilder(
            animation: _confettiCtrl,
            builder: (_, __) => CustomPaint(
              painter: _ConfettiPainter(
                  particles: _particles,
                  progress: _confettiCtrl.value),
              size: MediaQuery.of(context).size,
            ),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // ── Animated ring + checkmark ────────────────────
                  SizedBox(
                    width: 140, height: 140,
                    child: AnimatedBuilder(
                      animation: _ringAnim,
                      builder: (_, __) => CustomPaint(
                        painter: _CheckRingPainter(
                          progress: _ringAnim.value,
                          color: _accentColor,
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Headline + post info ─────────────────────────
                  FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: Column(
                        children: [
                          Text(_headline,
                              style: theme.textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                fontSize: 30,
                                letterSpacing: -0.5,
                              )),
                          const SizedBox(height: 10),
                          Text(_subline,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withOpacity(0.60),
                                height: 1.55,
                              )),
                          const SizedBox(height: 20),

                          // Post summary pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: _accentColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                              border: Border.all(
                                  color: _accentColor.withOpacity(0.25)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.label_rounded, size: 14,
                                    color: _accentColor),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Text(
                                    widget.args.title,
                                    style: TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w800,
                                      color: _accentColor),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Container(width: 3, height: 3,
                                    decoration: BoxDecoration(
                                      color: _accentColor.withOpacity(0.5),
                                      shape: BoxShape.circle)),
                                const SizedBox(width: 7),
                                Icon(Icons.location_on_rounded, size: 12,
                                    color: _accentColor.withOpacity(0.7)),
                                const SizedBox(width: 3),
                                Text(widget.args.zone,
                                    style: TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w600,
                                      color: _accentColor.withOpacity(0.8))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),

                          // ── What happens next ────────────────────
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text('What happens next',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(height: 14),
                          ..._steps.asMap().entries.map((e) {
                            return _NextStepTile(
                              step: e.value,
                              index: e.key,
                              isDark: isDark,
                              theme: theme,
                              entryAnim: _fadeAnim,
                            );
                          }),
                          const SizedBox(height: 28),

                          // ── Actions ──────────────────────────────
                          SizedBox(
                            width: double.infinity,
                            height: AppSizes.buttonLg,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                HapticFeedback.mediumImpact();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'View Post — coming in Phase 2!',
                                      style: TextStyle(fontWeight: FontWeight.w700)),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: _accentColor,
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _accentColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(AppSizes.radiusMd)),
                                textStyle: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 15),
                              ),
                              icon: const Icon(Icons.visibility_rounded, size: 18),
                              label: const Text('View My Post'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: AppSizes.buttonMd,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                // Pop until home — Phase 2 use GoRouter
                                Navigator.of(context)
                                    .popUntil((route) => route.isFirst);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _accentColor,
                                side: BorderSide(
                                    color: _accentColor.withOpacity(0.5)),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(AppSizes.radiusMd)),
                              ),
                              icon: const Icon(Icons.home_rounded, size: 18),
                              label: const Text('Back to Home',
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Share
                          TextButton.icon(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Share — coming in Phase 2!',
                                    style: TextStyle(fontWeight: FontWeight.w700)),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondary,
                            ),
                            icon: const Icon(Icons.share_rounded, size: 17),
                            label: const Text('Share Post',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Next step model ──────────────────────────────────────────────────────────

class _NextStep {
  const _NextStep({
    required this.icon,
    required this.color,
    required this.title,
    required this.desc,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String desc;
}

// ─── Next step tile ───────────────────────────────────────────────────────────

class _NextStepTile extends StatelessWidget {
  const _NextStepTile({
    required this.step,
    required this.index,
    required this.isDark,
    required this.theme,
    required this.entryAnim,
  });

  final _NextStep step;
  final int index;
  final bool isDark;
  final ThemeData theme;
  final Animation<double> entryAnim;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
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
              color: Colors.black.withOpacity(isDark ? 0.14 : 0.03),
              blurRadius: 8, offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: step.color.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(step.icon, size: 20, color: step.color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(step.desc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.55),
                        height: 1.45,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Check Ring Painter ───────────────────────────────────────────────────────

class _CheckRingPainter extends CustomPainter {
  const _CheckRingPainter({
    required this.progress,
    required this.color,
    required this.isDark,
  });

  final double progress;
  final Color color;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = size.width / 2 - 8;

    // Background circle
    final bgPaint = Paint()
      ..color = color.withOpacity(0.10)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), r, bgPaint);

    // Ring arc
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      ringPaint,
    );

    // Checkmark (appears after ring is 75% drawn)
    if (progress > 0.75) {
      final checkProgress = ((progress - 0.75) / 0.25).clamp(0.0, 1.0);
      final checkPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      // Check path: two segments
      // First segment (short): center-left → check bottom
      // Second segment (long): check bottom → check right
      final startX = cx - r * 0.35;
      final startY = cy + r * 0.0;
      final midX   = cx - r * 0.05;
      final midY   = cy + r * 0.32;
      final endX   = cx + r * 0.38;
      final endY   = cy - r * 0.28;

      // Animate first half then second half
      final path = Path();
      if (checkProgress <= 0.5) {
        final t  = checkProgress * 2;
        path.moveTo(startX, startY);
        path.lineTo(
          startX + (midX - startX) * t,
          startY + (midY - startY) * t,
        );
      } else {
        final t = (checkProgress - 0.5) * 2;
        path.moveTo(startX, startY);
        path.lineTo(midX, midY);
        path.lineTo(
          midX + (endX - midX) * t,
          midY + (endY - midY) * t,
        );
      }
      canvas.drawPath(path, checkPaint);
    }
  }

  @override
  bool shouldRepaint(_CheckRingPainter old) => old.progress != progress;
}

// ─── Confetti Painter ─────────────────────────────────────────────────────────

class _Particle {
  _Particle({
    required this.x,
    required this.delay,
    required this.speed,
    required this.size,
    required this.color,
    required this.angle,
    required this.spin,
    required this.isCircle,
  });

  final double x, delay, speed, size, angle, spin;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.particles, required this.progress});
  final List<_Particle> particles;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = ((progress - p.delay) / p.speed).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final px = p.x * size.width +
          math.sin(p.angle + t * 3) * 40;
      final py = -30 + t * (size.height * 0.7) * p.speed;
      final opacity = t < 0.7 ? 1.0 : (1.0 - (t - 0.7) / 0.3);
      final rotation = t * p.spin;

      final paint = Paint()
        ..color = p.color.withOpacity(opacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(rotation);

      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
              center: Offset.zero,
              width: p.size * 0.6,
              height: p.size * 1.2),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}