abstract class AppRoutePaths {
  AppRoutePaths._();

  // ── Paths ─────────────────────────────────────────────────────────────────

  /// Auth
  static const String login = '/';
  static const String register = '/register';

  /// Main shell (bottom nav host)
  static const String home = '/home';

  /// Create a new post (slides up from bottom)
  static const String createPost = '/create-post';

  /// Lost item detail — passes LostItem via GoRouter extra
  static const String lostDetail = '/lost-detail';

  /// Found item detail — passes FoundItem via GoRouter extra
  static const String foundDetail = '/found-detail';

  /// Global search (slides down from top)
  static const String search = '/search';

  /// Notification centre (slides in from right)
  static const String notifications = '/notifications';

  /// My Posts (slides in from right)
  static const String myPosts = '/my-posts';

  /// Edit an existing post — passes item via GoRouter extra
  /// :type is either "lost" or "found"
  static const String editPost = '/edit-post';

  /// Campus map zone browser (slides up)
  static const String campusMap = '/campus-map';

  /// Profile settings / edit profile (slides in from right)
  static const String profileSettings = '/profile-settings';

  /// Smart match results
  static const String smartMatch = '/smart-match';

  // ── Named identifiers ─────────────────────────────────────────────────────
  // Use with context.goNamed / context.pushNamed for type-safe navigation.

  static const String loginName         = 'login';
  static const String registerName      = 'register';
  static const String homeName          = 'home';
  static const String createPostName    = 'createPost';
  static const String lostDetailName    = 'lostDetail';
  static const String foundDetailName   = 'foundDetail';
  static const String searchName        = 'search';
  static const String notificationsName = 'notifications';
  static const String myPostsName       = 'myPosts';
  static const String editPostName      = 'editPost';
  static const String campusMapName     = 'campusMap';
  static const String profileSettingsName = 'profileSettings';
  static const String smartMatchName    = 'smartMatch';
}