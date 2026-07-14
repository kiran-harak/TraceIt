// lib/features/home/presentation/screens/main_shell_screen.dart
//
// UPDATED — 5-tab animated bottom nav bar (Home · Lost · Found · Chats · Profile)
// with notification badge, unread chat badge, haptic feedback, and
// an inline ChatsListScreen with dummy conversations.
//
// Place at: lib/features/home/presentation/screens/main_shell_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../../found_items/data/dummy_found_items.dart';
import '../../../found_items/domain/found_item_model.dart';
import '../../../lost_items/presentation/screens/lost_items_screen.dart';
import '../../../found_items/presentation/screens/found_items_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import 'home_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Shell
// ─────────────────────────────────────────────────────────────────────────────

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  // These will be replaced by a proper state-management layer (Riverpod / BLoC)
  int _unreadNotifications = 3;
  int _unreadChats = 2;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeScreen(),
      const LostItemsScreen(),
      const FoundItemsScreen(),
      ChatsListScreen(
        unreadCount: _unreadChats,
        onChatsRead: () => setState(() => _unreadChats = 0),
      ),
      const ProfileScreen(),
    ];
  }

  void _onTabTap(int index) {
    if (index == _currentIndex) return;
    HapticFeedback.lightImpact();
    setState(() => _currentIndex = index);

    // Mark notifications read when profile tab opened
    if (index == 4 && _unreadNotifications > 0) {
      setState(() => _unreadNotifications = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabTap,
        isDark: isDark,
        badges: {1: 0, 3: _unreadChats},
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom Bottom Nav Bar
// ─────────────────────────────────────────────────────────────────────────────

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.isDark,
    required this.badges,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isDark;
  final Map<int, int> badges; // index → unread count (0 = dot only)

  static const _items = [
    _NavItemData(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    _NavItemData(
      icon: Icons.search_outlined,
      activeIcon: Icons.search_rounded,
      label: 'Lost',
    ),
    _NavItemData(
      icon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2_rounded,
      label: 'Found',
    ),
    _NavItemData(
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      label: 'Chats',
    ),
    _NavItemData(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  Color _activeColor(int index) {
    switch (index) {
      case 1:
        return AppColors.lostColor;
      case 2:
        return AppColors.foundColor;
      case 3:
        return AppColors.primary;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(isDark),
        border: Border(
          top: BorderSide(color: AppColors.divider(isDark), width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.only(bottom: bottomPadding > 0 ? bottomPadding : 8),
      child: Row(
        children: List.generate(_items.length, (i) {
          final item = _items[i];
          final isSelected = i == currentIndex;
          final color = _activeColor(i);
          final badge = badges[i] ?? 0;
          final hasBadge = badges.containsKey(i) && badge > 0;

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: AppSizes.durationNormal,
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon with pill and badge
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        AnimatedContainer(
                          duration: AppSizes.durationNormal,
                          curve: Curves.easeInOutCubic,
                          width: isSelected ? 52 : 40,
                          height: 32,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? color.withOpacity(0.13)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusFull,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: AnimatedSwitcher(
                            duration: AppSizes.durationFast,
                            child: Icon(
                              isSelected ? item.activeIcon : item.icon,
                              key: ValueKey(isSelected),
                              size: 22,
                              color: isSelected
                                  ? color
                                  : AppColors.textLow(isDark),
                            ),
                          ),
                        ),
                        // Badge
                        if (hasBadge)
                          Positioned(
                            right: isSelected ? -2 : 4,
                            top: 0,
                            child: Container(
                              padding: badge > 9
                                  ? const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    )
                                  : null,
                              width: badge > 9 ? null : 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusFull,
                                ),
                                border: Border.all(
                                  color: AppColors.surface(isDark),
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                badge > 99 ? '99+' : '$badge',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    // Label
                    AnimatedDefaultTextStyle(
                      duration: AppSizes.durationFast,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? color : AppColors.textLow(isDark),
                        letterSpacing: 0.1,
                      ),
                      child: Text(item.label),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

// ─────────────────────────────────────────────────────────────────────────────
// Chats List Screen
// ─────────────────────────────────────────────────────────────────────────────

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({
    super.key,
    required this.unreadCount,
    required this.onChatsRead,
  });
  final int unreadCount;
  final VoidCallback onChatsRead;

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  // Dummy conversation threads — replace with repository layer
  late final List<_ChatThread> _threads;

  @override
  void initState() {
    super.initState();
    final watch = DummyFoundItems.all.firstWhere((i) => i.id == 'found005');
    final flask = DummyFoundItems.all.firstWhere((i) => i.id == 'found003');
    _threads = [
      _ChatThread(
        item: watch,
        lastMessage: 'Great! I\'ll meet you at the library at 4pm.',
        lastMessageTime: DateTime.now().subtract(const Duration(minutes: 18)),
        unread: 2,
        isFinderView: false,
      ),
      _ChatThread(
        item: flask,
        lastMessage: 'Yes, the sticker says "KP" — that\'s me!',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
        unread: 0,
        isFinderView: true,
      ),
    ];
  }

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.bg(isDark),
      appBar: AppBar(
        backgroundColor: AppColors.surface(isDark),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Messages',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textHigh(isDark),
                letterSpacing: -0.3,
              ),
            ),
            Text(
              '${_threads.length} active conversations',
              style: TextStyle(fontSize: 11, color: AppColors.textMid(isDark)),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.edit_outlined,
              size: 20,
              color: AppColors.textMid(isDark),
            ),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.8),
          child: Divider(
            height: 0.8,
            thickness: 0.8,
            color: AppColors.divider(isDark),
          ),
        ),
      ),
      body: _threads.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _threads.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: AppColors.divider(isDark),
                indent: 76,
              ),
              itemBuilder: (_, i) => _ChatThreadTile(
                thread: _threads[i],
                isDark: isDark,
                onTap: () {
                  HapticFeedback.lightImpact();
                  setState(() => _threads[i] = _threads[i].copyWith(unread: 0));
                  widget.onChatsRead();
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, anim, __) => ChatScreen(
                        item: _threads[i].item,
                        isFinderView: _threads[i].isFinderView,
                      ),
                      transitionsBuilder: (_, anim, __, child) =>
                          FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position:
                                  Tween<Offset>(
                                    begin: const Offset(0, 0.04),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: anim,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                              child: child,
                            ),
                          ),
                      transitionDuration: const Duration(milliseconds: 300),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 32,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No messages yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textHigh(isDark),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Chats open automatically when a\nclaim is verified.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMid(isDark),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// Chat Thread Model

class _ChatThread {
  const _ChatThread({
    required this.item,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unread,
    required this.isFinderView,
  });
  final FoundItem item;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unread;
  final bool isFinderView;

  _ChatThread copyWith({int? unread}) => _ChatThread(
    item: item,
    lastMessage: lastMessage,
    lastMessageTime: lastMessageTime,
    unread: unread ?? this.unread,
    isFinderView: isFinderView,
  );
}

// Chat Thread Tile

class _ChatThreadTile extends StatelessWidget {
  const _ChatThreadTile({
    required this.thread,
    required this.isDark,
    required this.onTap,
  });
  final _ChatThread thread;
  final bool isDark;
  final VoidCallback onTap;

  String get _timeLabel {
    final diff = DateTime.now().difference(thread.lastMessageTime);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = thread.unread > 0;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            // Item icon avatar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: AppColors.foundGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(thread.item.icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          thread.item.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: hasUnread
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: AppColors.textHigh(isDark),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _timeLabel,
                        style: TextStyle(
                          fontSize: 11,
                          color: hasUnread
                              ? AppColors.primary
                              : AppColors.textLow(isDark),
                          fontWeight: hasUnread
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          thread.lastMessage,
                          style: TextStyle(
                            fontSize: 12,
                            color: hasUnread
                                ? AppColors.textHigh(isDark)
                                : AppColors.textMid(isDark),
                            fontWeight: hasUnread
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread)
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${thread.unread}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Role label
                  Row(
                    children: [
                      Icon(
                        thread.isFinderView
                            ? Icons.inventory_2_rounded
                            : Icons.search_rounded,
                        size: 10,
                        color: AppColors.textLow(isDark),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        thread.isFinderView
                            ? 'You found this'
                            : 'You claimed this',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textLow(isDark),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
