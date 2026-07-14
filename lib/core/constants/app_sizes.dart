/// Single source of truth for spacing, radius, icon size, and layout
/// constraints used throughout TraceIt.
///
/// All values are plain [double]s so they can be used directly with
/// [BorderRadius.circular], [EdgeInsets], [SizedBox], etc.
///
/// Follow the 4-pt grid: every spacing value is a multiple of 4.
abstract class AppSizes {
  AppSizes._();

  // ── Border Radius ─────────────────────────────────────────────────────────────
  /// 4 px – tiny chips, inline badges, skeleton rects.
  static const double radiusXs   =   4.0;
  /// 8 px – input fields, small cards.
  static const double radiusSm   =   8.0;
  /// 12 px – standard cards, dropdowns, bottom-bar buttons.
  static const double radiusMd   =  12.0;
  /// 16 px – feature cards, info banners, authority banners.
  static const double radiusLg   =  16.0;
  /// 20 px – modals, bottom sheets, large hero cards.
  static const double radiusXl   =  20.0;
  /// 28 px – success dialogs, profile avatars.
  static const double radius2Xl  =  28.0;
  /// Backward-compatible alias for [radius2Xl].
  static const double radiusXl2  =  radius2Xl;
  /// 999 px – fully-rounded pills (chips, FABs, toggle pills).
  static const double radiusFull = 999.0;

  // ── Spacing – 4-pt grid ───────────────────────────────────────────────────────
  static const double s1  =   4.0;
  static const double s2  =   8.0;
  static const double s3  =  12.0;
  static const double s4  =  16.0;
  static const double s5  =  20.0;
  static const double s6  =  24.0;
  static const double s8  =  32.0;
  static const double s10 =  40.0;
  static const double s12 =  48.0;
  static const double s16 =  64.0;
  static const double s20 =  80.0;
  static const double s24 =  96.0;

  // ── Spacing shorthand aliases ─────────────────────────────────────────────────
  /// 4 px  – alias for [s1].  Tightest inline spacing.
  static const double xs =  s1;   //  4.0
  /// 8 px  – alias for [s2].  Small inline spacing.
  static const double sm =  s2;   //  8.0
  /// 16 px – alias for [s4].  Standard component padding (= [cardPadding]).
  static const double md =  s4;   // 16.0
  /// 24 px – alias for [s6].  Standard section spacing (= [sectionSpacing]).
  static const double lg =  s6;   // 24.0
  /// 32 px – alias for [s8].  Large section / screen padding.
  static const double xl =  s8;   // 32.0
  /// 40 px – alias for [s10]. Extra-large spacing, section gaps.
  static const double xl2 = s10;  // 40.0
  static const double xl5 = s16;  // 64.0

  // ── Icon Sizes ────────────────────────────────────────────────────────────────
  /// 12 px – tiny inline icons (row decorators, chip icons).
  static const double iconXs  =  12.0;
  /// 16 px – compact icons inside buttons or chips.
  static const double iconSm  =  16.0;
  /// 20 px – standard list-tile and card icons.
  static const double iconMd  =  20.0;
  /// 24 px – AppBar action icons, nav-bar icons.
  static const double iconLg  =  24.0;
  /// 32 px – feature icon inside a coloured container.
  static const double iconXl  =  32.0;
  /// 48 px – hero empty-state illustration icons.
  static const double icon2Xl =  48.0;
  /// 56 px – large hero illustration icons (alias used by notification screens).
  static const double iconXl3 =  56.0;

  // ── Avatar / Container Sizes ──────────────────────────────────────────────────
  /// 32 px – compact avatar (timeline dots, small profile chips).
  static const double avatarSm  =  32.0;
  /// 44 px – standard avatar (reporter card, claim card).
  static const double avatarMd  =  44.0;
  /// 56 px – large avatar (profile screen header).
  static const double avatarLg  =  56.0;
  /// 72 px – hero item icon (detail screen).
  static const double avatarXl  =  72.0;
  /// 96 px – profile screen avatar.
  static const double avatar2Xl =  96.0;

  // ── Touch Targets ─────────────────────────────────────────────────────────────
  /// Minimum tappable area per WCAG / Apple HIG recommendation.
  static const double minTouchTarget = 44.0;
  /// Standard button height.
  static const double buttonHeight   = 52.0;
  /// Large button height – same as standard for consistency.
  static const double buttonLg       = 52.0;
  /// Compact button height – secondary actions.
  static const double buttonHeightSm = 40.0;
  static const double buttonMd = 48.0;

  // ── Icon Box Sizes ────────────────────────────────────────────────────────────
  /// 32 px – small icon container (settings list rows, profile tiles).
  static const double iconBoxSm = 32.0;
  /// 48 px – medium icon container.
  static const double iconBoxMd = 48.0;
  /// 64 px – large icon container (empty-state hero icons).
  static const double iconBoxXl = 64.0;
  static const double iconBoxLg = 56.0;

  // ── Layout Constraints ────────────────────────────────────────────────────────
  /// Horizontal page padding (left/right screen edge).
  static const double pagePaddingH  =  20.0;
  /// Vertical section spacing between major content blocks.
  static const double sectionSpacing =  24.0;
  /// Maximum content width for tablet/desktop scaling.
  static const double maxContentWidth = 480.0;
  /// Height of the custom bottom nav bar (excludes safe-area padding).
  static const double bottomNavHeight =  64.0;
  /// Height of the sticky action bar at the bottom of detail screens.
  static const double actionBarHeight =  80.0;
  static const double scrollBottomPadding = 80.0;
  static const double pageHorizontalPadding = 20.0;

  // ── Cards / Tiles ─────────────────────────────────────────────────────────────
  /// Internal padding for a standard card.
  static const double cardPadding  = 16.0;
  /// Gap between stacked cards in a list.
  static const double cardGap      = 12.0;
  /// Chip / badge internal horizontal padding.
  static const double chipPaddingH = 10.0;
  /// Chip / badge internal vertical padding.
  static const double chipPaddingV =  5.0;

  // ── Animation Durations ───────────────────────────────────────────────────────
  // Duration constants (use directly wherever a [Duration] is accepted).

  /// 150 ms – fast UI micro-animations (hover, tap feedback).
  static const Duration durationFast = Duration(milliseconds: 150);
  /// 250 ms – standard UI transitions (card expand, tab switch).
  static const Duration durationMid  = Duration(milliseconds: 250);
  static const Duration durationNormal = Duration(milliseconds: 300);
  /// 420 ms – slow entrance animations (screen entry, bottom-sheet open).
  static const Duration durationSlow = Duration(milliseconds: 420);
  /// 60 ms – stagger delay between list items during entry animation.
  static const Duration staggerDelay = Duration(milliseconds: 60);

  // Integer millisecond versions — required when passing to
  // `Duration(milliseconds: ...)` inside a `const` expression, e.g.:
  //   AnimationController(duration: const Duration(milliseconds: AppSizes.durationFastMs))

  /// 150 – integer version of [durationFast] for const Duration constructors.
  static const int durationFastMs = 150;
  /// 250 – integer version of [durationMid] for const Duration constructors.
  static const int durationMidMs  = 250;
  /// 420 – integer version of [durationSlow] for const Duration constructors.
  static const int durationSlowMs = 420;

  static const int durationMedium = 250;
}