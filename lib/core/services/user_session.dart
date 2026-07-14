import 'package:supabase_flutter/supabase_flutter.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  user_session.dart
//
//  Lightweight in-memory session store synced with Supabase.
// ─────────────────────────────────────────────────────────────────────────────

class UserSession {
  UserSession._();
  static final UserSession instance = UserSession._();

  // ── Fields ─────────────────────────────────────────────────────────────────
  String id     = '';
  String name   = '';
  String email  = '';
  String year   = '';
  String branch = '';

  /// Convenience: two-letter avatar initials derived from [name].
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '??';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  // ── Populate from Supabase ─────────────────────────────────────────────────
  Future<void> sync() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      clear();
      return;
    }

    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data != null) {
        id     = user.id;
        name   = data['name'] as String? ?? '';
        email  = data['email'] as String? ?? user.email ?? '';
        year   = data['year'] as String? ?? '';
        branch = data['branch'] as String? ?? '';
      }
    } catch (e) {
      // Failed to fetch profile
      clear();
    }
  }

  void clear() {
    id = name = email = year = branch = '';
  }
}
