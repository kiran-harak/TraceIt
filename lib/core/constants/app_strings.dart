abstract class AppStrings {
  AppStrings._();

  // ── App identity ───────────────────────────────────────────────────────────
  static const String appName      = 'SPIT Lost & Found';
  static const String appTagline   = 'Reuniting the SPIT community';
  static const String appVersion   = 'v1.0.0 MVP';
  static const String collegeShort = 'SPIT';
  static const String collegeFull  = 'Sardar Patel Institute of Technology';
  static const String campusLabel  = 'SPIT Campus';

  // ── Navigation ─────────────────────────────────────────────────────────────
  static const String navHome    = 'Home';
  static const String navLost    = 'Lost';
  static const String navFound   = 'Found';
  static const String navProfile = 'Profile';
  static const String profile    = 'Profile';

  // ── Home screen ────────────────────────────────────────────────────────────
  static const String recentlyLost     = 'Recently Lost';
  static const String recentlyFound    = 'Recently Found';
  static const String quickActions     = 'Quick Actions';
  static const String campusZonesTitle = 'Campus Zones';
  static const String myActivity       = 'My Activity';
  static const String seeAll           = 'See all';

  static const String actionReportLost  = 'Report Lost';
  static const String actionReportFound = 'Report Found';
  static const String actionCampusMap   = 'Campus Map';
  static const String actionMyPosts     = 'My Posts';

  // ── Stats labels (both variants) ───────────────────────────────────────────
  static const String statLost      = 'Lost';
  static const String statFound     = 'Found';
  static const String statResolved  = 'Resolved';
  static const String statPosts     = 'Posts';
  static const String statsLost     = 'Lost';
  static const String statsFound    = 'Found';
  static const String statsResolved = 'Resolved';

  // ── Quick Action subtitles ─────────────────────────────────────────────────
  static const String reportLost      = 'Report Lost Item';
  static const String reportLostSub   = 'Lost something on campus?';
  static const String reportFound     = 'Report Found Item';
  static const String reportFoundSub  = 'Found something? Help reunite it';
  static const String browseAll       = 'Browse All';
  static const String browseAllSub    = 'Search all lost & found posts';
  static const String campusMap       = 'Campus Map';
  static const String campusMapSub    = 'Browse items by campus zone';
  static const String myPostsSub      = 'View and manage your posts';
  static const String notificationsSub = 'Stay updated on your items';

  // ── Search / filter ────────────────────────────────────────────────────────
  static const String searchLostHint   = 'Search lost items, location…';
  static const String searchFoundHint  = 'Search found items, location…';
  static const String searchGlobalHint = 'Search lost or found items…';
  static const String noResults        = 'No results found';
  static const String noResultsSub     = 'Try a different keyword or clear the search';
  static const String filterBy         = 'Filter by';
  static const String sortBy           = 'Sort by';

  // ── Status labels ──────────────────────────────────────────────────────────
  static const String statusAll       = 'All';
  static const String statusActive    = 'Active';
  static const String statusResolved  = 'Resolved';
  static const String statusUnclaimed = 'Unclaimed';
  static const String statusClaimed   = 'Claimed';
  static const String active          = 'Active';
  static const String resolved        = 'Resolved';

  // ── Item detail ────────────────────────────────────────────────────────────
  static const String description  = 'Description';
  static const String reportedOn   = 'Reported on';
  static const String lastSeen     = 'Last seen at';
  static const String foundAt      = 'Found at';
  static const String handoverAt   = 'Currently at';
  static const String postedBy     = 'POSTED BY';
  static const String contactOwner = 'Contact Reporter';
  static const String markResolved = 'Mark as Resolved';
  static const String markClaimed  = 'Mark as Claimed';
  static const String editPost     = 'Edit Post';
  static const String deletePost   = 'Delete Post';
  static const String sharePost    = 'Share';
  static const String viewPost     = 'View Post';
  static const String view         = 'View';
  static const String cancel       = 'Cancel';
  static const String delete       = 'Delete';
  static const String lost         = 'Lost';
  static const String found        = 'Found';

  // ── Delete / resolve confirmation ──────────────────────────────────────────
  static const String deletePostConfirm = 'Are you sure you want to delete this post? This action cannot be undone.';

  // ── Empty states ───────────────────────────────────────────────────────────
  static const String lostItemsEmpty     = 'No lost items yet';
  static const String lostItemsEmptySub  = 'When someone reports a lost item on campus, it will appear here.';
  static const String foundItemsEmpty    = 'No found items yet';
  static const String foundItemsEmptySub = 'When someone reports a found item on campus, it will appear here.';
  static const String noPostsYet         = 'Nothing here yet';
  static const String noPostsYetSub      = 'Posts will appear here once added.';
  static const String noActivePosts      = 'No active posts';
  static const String noResolvedPosts    = 'No resolved posts';
  static const String noActivePostsSub   = 'Your active posts will appear here.';
  static const String noResolvedPostsSub = 'Your resolved posts will appear here.';

  // ── Auth ───────────────────────────────────────────────────────────────────
  static const String signIn          = 'Sign In';
  static const String signUp          = 'Sign Up';
  static const String signOut         = 'Sign Out';
  static const String googleSignIn    = 'Continue with Google';
  static const String emailHint       = 'College email address';
  static const String passwordHint    = 'Password';
  static const String forgotPassword  = 'Forgot password?';
  static const String createAccount   = 'Create account';
  static const String alreadyAccount  = 'Already have an account? Sign in';
  static const String collegeEmailOnly = 'Please use your spit.ac.in email address';
  static const String verifyEmail     = 'Verify your email';
  static const String verifyEmailSub  = 'A verification link has been sent to your college email.';

  // ── Validation ─────────────────────────────────────────────────────────────
  static const String validationRequired      = 'This field is required';
  static const String validationEmailInvalid  = 'Enter a valid email address';
  static const String validationEmailNotSpit  = 'Only spit.ac.in email addresses are allowed';
  static const String validationPasswordShort = 'Password must be at least 6 characters';
  static const String validationTitleShort    = 'Title must be at least 3 characters';
  static const String validationDescShort     = 'Please add a brief description';

  // ── Create post ────────────────────────────────────────────────────────────
  static const String reportLostItem  = 'Report Lost Item';
  static const String reportFoundItem = 'Report Found Item';
  static const String itemTitle       = 'Item title';
  static const String itemTitleHint   = 'e.g. Black iPhone 14, Blue Backpack';
  static const String itemDescription = 'Description';
  static const String itemDescHint    = 'Describe the item clearly – colour, brand, any marks';
  static const String itemCategory    = 'Category';
  static const String itemLocation    = 'Location Zone';
  static const String itemDate        = 'Date';
  static const String addPhoto        = 'Add Photo';
  static const String submitPost      = 'Submit Post';
  static const String postPublished   = 'Your post has been published!';

  // ── Notifications ──────────────────────────────────────────────────────────
  static const String notifications     = 'Notifications';
  static const String noNotifications   = 'No notifications yet';
  static const String noNotificationsSub = 'You will be notified when someone responds to your posts.';
  static const String markAllRead       = 'Mark all read';

  // ── Profile & settings ─────────────────────────────────────────────────────
  static const String editProfile    = 'Edit Profile';
  static const String myPosts        = 'My Posts';
  static const String account        = 'Account';
  static const String preferences    = 'Preferences';
  static const String about          = 'About';
  static const String privacyPolicy  = 'Privacy Policy';
  static const String helpSupport    = 'Help & Support';
  static const String appearance     = 'Appearance';
  static const String language       = 'Language';
  static const String languageDefault = 'English';
  static const String saveChanges    = 'Save Changes';
  static const String profileUpdated = 'Profile updated!';
  static const String fullName       = 'Full Name';
  static const String department     = 'Department';
  static const String rollNumber     = 'Roll Number';
  static const String yearOfStudy    = 'Year of Study';
  static const String contactNumber  = 'Contact Number (optional)';

  // ── Roles ──────────────────────────────────────────────────────────────────
  static const String roleStudent = 'Student';
  static const String roleFaculty = 'Faculty';
  static const String roleAdmin   = 'Admin';

  // ── Toasts / Snackbars ─────────────────────────────────────────────────────
  static const String comingSoon            = 'Coming in Phase 2!';
  static const String errorGeneric          = 'Something went wrong. Please try again.';
  static const String errorNoInternet       = 'No internet connection.';
  static const String successPostCreated    = 'Post submitted successfully!';
  static const String successPostDeleted    = 'Post deleted.';
  static const String successResolved       = 'Marked as resolved!';
  static const String successMarkedResolved = 'Marked as resolved!';
  static const String successMarkedClaimed  = 'Marked as claimed!';
  static const String successDeleted        = 'Post deleted.';

  // ── My Posts screen ────────────────────────────────────────────────────────

  // ── Item categories ────────────────────────────────────────────────────────
  static const List<String> itemCategories = [
    'All', 'Electronics', 'ID Cards', 'Bags', 'Books',
    'Clothing', 'Keys', 'Stationery', 'Jewellery', 'Sports', 'Other',
  ];

  // ── Campus zones ───────────────────────────────────────────────────────────
  static const List<String> campusZones = [
    'Library', 'Canteen', 'SPJIMR Mess', 'Hostel', 'Parking Lot',
    'Classroom Block', 'Lake Area', 'Admin Block', 'Sports Ground',
    'Workshop', 'Seminar Hall', 'Main Gate',
  ];

  // ── Sort options ───────────────────────────────────────────────────────────
  static const List<String> sortOptions = [
    'Newest first', 'Oldest first', 'By category', 'By location',
  ];
}