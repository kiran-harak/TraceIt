// lib/features/chat/presentation/screens/chat_screen.dart
//
// Anonymous verified chat between finder and claimant.
// Unlocked only after ClaimStatus.verified — opened from FoundItemDetailScreen.
//
// Phase 1: local state with dummy seed messages.
// Phase 2: replace _messages with a Firestore stream.
//
// Place at: lib/features/chat/presentation/screens/chat_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../found_items/domain/found_item_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ChatMessage model (Phase 2: replace with Firestore document)
// ─────────────────────────────────────────────────────────────────────────────

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.isMine,
    this.isRead = false,
    this.isSystem = false,
  });

  final String id;
  final String text;
  final DateTime timestamp;

  /// True when sent by the current user (right bubble).
  final bool isMine;

  /// True once the other party has read the message.
  final bool isRead;

  /// True for system event messages (identity reveal, chat opened).
  final bool isSystem;

  ChatMessage copyWith({bool? isRead}) => ChatMessage(
    id: id,
    text: text,
    timestamp: timestamp,
    isMine: isMine,
    isRead: isRead ?? this.isRead,
    isSystem: isSystem,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ChatScreen
// ─────────────────────────────────────────────────────────────────────────────

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.item,

    /// Pass true when the current user is the finder of the item.
    /// Pass false when the current user is the claimant.
    this.isFinderView = true,
  });

  final FoundItem item;
  final bool isFinderView;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  // ── State ─────────────────────────────────────────────────────────────────
  late FoundItem _item;
  late List<ChatMessage> _messages;
  bool _isTypingOther = false;
  bool _showScrollFab = false;

  // ── Controllers ───────────────────────────────────────────────────────────
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _inputFocus = FocusNode();

  // ── Animations ────────────────────────────────────────────────────────────
  late final AnimationController _typingCtrl;
  late final AnimationController _fabCtrl;
  late final Animation<double> _fabScale;

  // ── Computed names ────────────────────────────────────────────────────────
  String get _myDisplayName => widget.isFinderView
      ? _item.reporterName
      : (_item.isIdentityRevealed
            ? (_item.claimantName ?? 'You')
            : 'You (Anonymous)');

  String get _otherDisplayName {
    if (widget.isFinderView) {
      return _item.isIdentityRevealed
          ? (_item.claimantName ?? 'Claimant')
          : 'Anonymous Claimer';
    } else {
      return _item.isIdentityRevealed ? _item.reporterName : 'Anonymous Finder';
    }
  }

  String get _otherInitials {
    final name = _otherDisplayName;
    if (name.startsWith('Anonymous')) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    _messages = _buildSeedMessages();

    _typingCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _fabCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _fabScale = CurvedAnimation(parent: _fabCtrl, curve: Curves.easeOut);

    _scrollCtrl.addListener(_onScroll);

    // Simulate other party typing after 1.5 s
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _isTypingOther = true);
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _isTypingOther = false;
            _messages = [
              ..._messages,
              ChatMessage(
                id: 'auto_${DateTime.now().millisecondsSinceEpoch}',
                text: widget.isFinderView
                    ? 'Thanks for replying! When can I come to collect?'
                    : 'I\'ll be near the library entrance at 4 PM today.',
                timestamp: DateTime.now(),
                isMine: false,
                isRead: false,
              ),
            ];
          });
          _scrollToBottom();
        }
      });
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    _inputFocus.dispose();
    _typingCtrl.dispose();
    _fabCtrl.dispose();
    super.dispose();
  }

  // ── Seed messages ─────────────────────────────────────────────────────────

  List<ChatMessage> _buildSeedMessages() {
    final now = DateTime.now();
    return [
      ChatMessage(
        id: 'sys_001',
        text:
            '🔒 Chat unlocked after successful verification.\n'
            'Both parties are currently anonymous.',
        timestamp: now.subtract(const Duration(hours: 2)),
        isMine: false,
        isSystem: true,
      ),
      ChatMessage(
        id: 'msg_001',
        text: widget.isFinderView
            ? 'Hi! I found your item and it\'s safe with me.'
            : 'Hi! I think I may have found your item.',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 55)),
        isMine: widget.isFinderView,
        isRead: true,
      ),
      ChatMessage(
        id: 'msg_002',
        text: widget.isFinderView
            ? 'Oh great! What does it look like exactly?'
            : 'Could you describe it a bit more?',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 50)),
        isMine: !widget.isFinderView,
        isRead: true,
      ),
      ChatMessage(
        id: 'msg_003',
        text: widget.isFinderView
            ? 'It matches your description perfectly. Can we meet today?'
            : 'Sure, I can bring it to the library entrance.',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 40)),
        isMine: widget.isFinderView,
        isRead: true,
      ),
      ChatMessage(
        id: 'msg_004',
        text: widget.isFinderView
            ? 'Yes! I\'m free after 4 PM today.'
            : 'I\'m available after 3 PM, any spot on campus works.',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 35)),
        isMine: !widget.isFinderView,
        isRead: false,
      ),
    ];
  }

  // ── Scroll ────────────────────────────────────────────────────────────────

  void _onScroll() {
    final atBottom =
        _scrollCtrl.offset >= _scrollCtrl.position.maxScrollExtent - 120;
    if (!atBottom && !_showScrollFab) {
      setState(() => _showScrollFab = true);
      _fabCtrl.forward();
    } else if (atBottom && _showScrollFab) {
      _fabCtrl.reverse().then((_) {
        if (mounted) setState(() => _showScrollFab = false);
      });
    }
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        if (animated) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: AppSizes.durationMid,
            curve: Curves.easeOut,
          );
        } else {
          _scrollCtrl.jumpTo(_scrollCtrl.position.maxScrollExtent);
        }
      }
    });
  }

  // ── Send ──────────────────────────────────────────────────────────────────

  void _sendMessage() {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.lightImpact();

    setState(() {
      _messages = [
        ..._messages,
        ChatMessage(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          text: text,
          timestamp: DateTime.now(),
          isMine: true,
          isRead: false,
        ),
      ];
    });
    _inputCtrl.clear();
    _scrollToBottom();
  }

  // ── Reveal Identity ───────────────────────────────────────────────────────

  void _onRevealIdentity() {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark
              ? AppColors.surfaceDark
              : AppColors.surfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusXl),
          ),
          title: const Text(
            'Reveal Identities?',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: Text(
            'Both your name and the other party\'s name will be visible to '
            'each other. This cannot be undone.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textMid(isDark),
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textMid(isDark)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _item = _item.copyWith(isIdentityRevealed: true);
                  _messages = [
                    ..._messages,
                    ChatMessage(
                      id: 'sys_reveal_${DateTime.now().millisecondsSinceEpoch}',
                      text:
                          '✅ Identities revealed.\n'
                          'Finder: ${_item.reporterName}\n'
                          'Claimant: ${_item.claimantName ?? 'Unknown'}',
                      timestamp: DateTime.now(),
                      isMine: false,
                      isSystem: true,
                    ),
                  ];
                });
                _scrollToBottom();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Reveal',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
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
      backgroundColor: isDark ? AppColors.bgDark : const Color(0xFFEEF2F6),
      appBar: _buildAppBar(theme, isDark),
      body: Column(
        children: [
          // Identity reveal banner
          if (!_item.isIdentityRevealed)
            _IdentityRevealBanner(isDark: isDark, onReveal: _onRevealIdentity),

          // Messages list
          Expanded(
            child: Stack(
              children: [
                ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: _messages.length + (_isTypingOther ? 1 : 0),
                  itemBuilder: (ctx, index) {
                    // Typing indicator
                    if (_isTypingOther && index == _messages.length) {
                      return _TypingIndicator(
                        isDark: isDark,
                        initials: _otherInitials,
                        ctrl: _typingCtrl,
                      );
                    }
                    final msg = _messages[index];
                    final showDate =
                        index == 0 ||
                        !_isSameDay(
                          _messages[index - 1].timestamp,
                          msg.timestamp,
                        );
                    return Column(
                      children: [
                        if (showDate)
                          _DateSeparator(date: msg.timestamp, isDark: isDark),
                        msg.isSystem
                            ? _SystemBubble(msg: msg, isDark: isDark)
                            : _MessageBubble(
                                msg: msg,
                                isDark: isDark,
                                otherInitials: _otherInitials,
                                showAvatar: _shouldShowAvatar(index),
                              ),
                      ],
                    );
                  },
                ),

                // Scroll-to-bottom FAB
                if (_showScrollFab)
                  Positioned(
                    bottom: 12,
                    right: 16,
                    child: ScaleTransition(
                      scale: _fabScale,
                      child: FloatingActionButton.small(
                        onPressed: _scrollToBottom,
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        child: const Icon(Icons.keyboard_arrow_down_rounded),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Input bar
          _InputBar(
            ctrl: _inputCtrl,
            focus: _inputFocus,
            isDark: isDark,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ThemeData theme, bool isDark) {
    return AppBar(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 18,
          color: AppColors.textHigh(isDark),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Row(
        children: [
          // Avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.isFinderView
                    ? AppColors.lostGradient
                    : AppColors.foundGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              _otherInitials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _otherDisplayName,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _item.title,
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.textLow(isDark),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (!_item.isIdentityRevealed)
          TextButton.icon(
            onPressed: _onRevealIdentity,
            icon: const Icon(Icons.person_rounded, size: 14),
            label: const Text(
              'Reveal',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          ),
        IconButton(
          icon: Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: AppColors.textMid(isDark),
          ),
          onPressed: () => _showItemInfo(isDark),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.divider(isDark)),
      ),
    );
  }

  // ── Item Info Bottom Sheet ────────────────────────────────────────────────

  void _showItemInfo(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.softBorder(isDark),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'About this chat',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textLow(isDark),
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: AppColors.foundGradient),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_item.icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _item.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textHigh(isDark),
                        ),
                      ),
                      Text(
                        '${_item.category} · ${_item.location}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textLow(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.08),
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(color: AppColors.info.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.shield_rounded,
                    size: 14,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This chat is private and only visible to the finder '
                      'and verified claimant.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMid(isDark),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _shouldShowAvatar(int index) {
    final msg = _messages[index];
    if (msg.isMine || msg.isSystem) return false;
    final isLast = index == _messages.length - 1;
    if (isLast) return true;
    final next = _messages[index + 1];
    return next.isMine || next.isSystem;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Identity Reveal Banner
// ─────────────────────────────────────────────────────────────────────────────

class _IdentityRevealBanner extends StatelessWidget {
  const _IdentityRevealBanner({required this.isDark, required this.onReveal});
  final bool isDark;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.primary.withOpacity(isDark ? 0.12 : 0.08),
      child: Row(
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            size: 14,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'You are chatting anonymously. Tap Reveal to share real names.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMid(isDark),
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onReveal,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
              child: const Text(
                'Reveal',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Date Separator
// ─────────────────────────────────────────────────────────────────────────────

class _DateSeparator extends StatelessWidget {
  const _DateSeparator({required this.date, required this.isDark});
  final DateTime date;
  final bool isDark;

  String _label() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return 'Today';
    if (d == today.subtract(const Duration(days: 1))) return 'Yesterday';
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
    return '${date.day} ${months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Divider(color: AppColors.softBorder(isDark), height: 1),
          ),
          const SizedBox(width: 12),
          Text(
            _label(),
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textLow(isDark),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Divider(color: AppColors.softBorder(isDark), height: 1),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// System Bubble
// ─────────────────────────────────────────────────────────────────────────────

class _SystemBubble extends StatelessWidget {
  const _SystemBubble({required this.msg, required this.isDark});
  final ChatMessage msg;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          constraints: const BoxConstraints(maxWidth: 300),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(isDark ? 0.12 : 0.07),
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            border: Border.all(color: AppColors.primary.withOpacity(0.18)),
          ),
          child: Text(
            msg.text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMid(isDark),
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Message Bubble
// ─────────────────────────────────────────────────────────────────────────────

class _MessageBubble extends StatefulWidget {
  const _MessageBubble({
    required this.msg,
    required this.isDark,
    required this.otherInitials,
    required this.showAvatar,
  });
  final ChatMessage msg;
  final bool isDark;
  final String otherInitials;
  final bool showAvatar;

  @override
  State<_MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<_MessageBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: Offset(widget.msg.isMine ? 0.05 : -0.05, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final isMine = widget.msg.isMine;
    final bg = isMine
        ? AppColors.primary
        : (widget.isDark ? AppColors.surface2Dark : Colors.white);
    final textColor = isMine ? Colors.white : AppColors.textHigh(widget.isDark);
    final timeColor = isMine
        ? Colors.white60
        : AppColors.textLow(widget.isDark);

    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisAlignment: isMine
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Other party avatar
              if (!isMine) ...[
                widget.showAvatar
                    ? Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.foundColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.otherInitials,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.foundColor,
                          ),
                        ),
                      )
                    : const SizedBox(width: 28),
                const SizedBox(width: 6),
              ],

              // Bubble
              Flexible(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.72,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isMine ? 16 : 4),
                      bottomRight: Radius.circular(isMine ? 4 : 16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(
                          widget.isDark ? 0.2 : 0.06,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        widget.msg.text,
                        style: TextStyle(
                          fontSize: 14,
                          color: textColor,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatTime(widget.msg.timestamp),
                            style: TextStyle(fontSize: 10, color: timeColor),
                          ),
                          if (isMine) ...[
                            const SizedBox(width: 4),
                            Icon(
                              widget.msg.isRead
                                  ? Icons.done_all_rounded
                                  : Icons.done_rounded,
                              size: 13,
                              color: widget.msg.isRead
                                  ? Colors.lightBlueAccent
                                  : Colors.white60,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (isMine) const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Typing Indicator
// ─────────────────────────────────────────────────────────────────────────────

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator({
    required this.isDark,
    required this.initials,
    required this.ctrl,
  });
  final bool isDark;
  final String initials;
  final AnimationController ctrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.foundColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.foundColor,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surface2Dark : Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (i) {
                return AnimatedBuilder(
                  animation: ctrl,
                  builder: (_, __) {
                    final offset = (ctrl.value + i * 0.33) % 1.0;
                    final opacity = offset < 0.5
                        ? offset * 2
                        : (1.0 - offset) * 2;
                    return Container(
                      width: 6,
                      height: 6,
                      margin: EdgeInsets.only(right: i < 2 ? 4.0 : 0),
                      decoration: BoxDecoration(
                        color: AppColors.textLow(
                          isDark,
                        ).withOpacity(0.4 + opacity * 0.6),
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Input Bar
// ─────────────────────────────────────────────────────────────────────────────

class _InputBar extends StatefulWidget {
  const _InputBar({
    required this.ctrl,
    required this.focus,
    required this.isDark,
    required this.onSend,
  });
  final TextEditingController ctrl;
  final FocusNode focus;
  final bool isDark;
  final VoidCallback onSend;

  @override
  State<_InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<_InputBar> {
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(() {
      final has = widget.ctrl.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        10,
        12,
        10 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        border: Border(
          top: BorderSide(color: AppColors.divider(widget.isDark)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Text field
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: widget.isDark
                    ? AppColors.surface2Dark
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              ),
              child: TextField(
                controller: widget.ctrl,
                focusNode: widget.focus,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textHigh(widget.isDark),
                ),
                decoration: InputDecoration(
                  hintText: 'Message…',
                  hintStyle: TextStyle(
                    color: AppColors.textLow(widget.isDark),
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
                onSubmitted: (_) => widget.onSend(),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Send button
          AnimatedContainer(
            duration: AppSizes.durationFast,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _hasText
                  ? AppColors.primary
                  : AppColors.softBorder(widget.isDark),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: _hasText ? widget.onSend : null,
              icon: const Icon(Icons.send_rounded, size: 18),
              color: _hasText ? Colors.white : AppColors.textLow(widget.isDark),
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
