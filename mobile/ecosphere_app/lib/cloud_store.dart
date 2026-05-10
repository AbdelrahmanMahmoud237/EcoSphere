import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_service.dart';
import 'session_store.dart';

// ─── Cloud profile model ──────────────────────────────────────────────────────
class CloudProfile {
  final String id;
  final String username;
  final String avatarUrl;
  final double totalCo2Kg;
  final double totalGreenKm;
  final int level;
  final int xp;
  final int globalRank;

  const CloudProfile({
    required this.id,
    required this.username,
    required this.avatarUrl,
    required this.totalCo2Kg,
    required this.totalGreenKm,
    required this.level,
    required this.xp,
    required this.globalRank,
  });

  String get initials {
    final parts = username.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return username.isNotEmpty ? username.substring(0, 2).toUpperCase() : 'EC';
  }
}

// ─── Leaderboard entry ────────────────────────────────────────────────────────
class LeaderEntry {
  final int rank;
  final String username;
  final double totalCo2Kg;
  final int level;
  final bool isMe;

  const LeaderEntry({
    required this.rank,
    required this.username,
    required this.totalCo2Kg,
    required this.level,
    required this.isMe,
  });
}

// ─── Cloud Store ──────────────────────────────────────────────────────────────
class CloudStore {
  static final _db = Supabase.instance.client;

  // ── Sync a completed session to Supabase ──────────────────────────────────
  static Future<void> syncSession(VerificationSession s) async {
    if (!AuthService.isSignedIn) return;
    try {
      await _db.from('sessions').insert({
        'user_id': AuthService.userId,
        'mode': s.mode,
        'distance_km': s.distanceKm,
        'duration_s': s.durationSeconds,
        'co2_saved_kg': s.carbon.savedKg,
        'ai_confidence': s.aiConfidence,
        'verification_tag': s.verificationTag,
        'created_at': s.timestamp.toIso8601String(),
      });

      // Update profile totals via RPC
      await _db.rpc('increment_profile_stats', params: {
        'p_user_id': AuthService.userId,
        'p_co2': s.carbon.savedKg,
        'p_km': s.distanceKm,
        'p_xp': _xpForSession(s),
      });
    } catch (e) {
      // Silently fail — local data is source of truth
    }
  }

  static int _xpForSession(VerificationSession s) {
    int xp = (s.carbon.savedKg * 10).toInt();
    xp += (s.distanceKm * 2).toInt();
    if (s.aiConfidence > 0.85) xp += 20;
    if (s.mode == 'walking') xp += 10;
    return xp.clamp(5, 500);
  }

  // ── Fetch user's cloud profile ────────────────────────────────────────────
  static Future<CloudProfile?> fetchProfile() async {
    if (!AuthService.isSignedIn) return null;
    try {
      final data = await _db
          .from('profiles')
          .select('*')
          .eq('id', AuthService.userId)
          .single();

      // Get rank
      final rankData = await _db
          .from('profiles')
          .select('id')
          .gt('total_co2_kg', data['total_co2_kg'] as double);
      final rank = (rankData as List).length + 1;

      return CloudProfile(
        id: data['id'] as String,
        username: data['username'] as String? ?? 'Eco Warrior',
        avatarUrl: data['avatar_url'] as String? ?? '',
        totalCo2Kg: (data['total_co2_kg'] as num?)?.toDouble() ?? 0,
        totalGreenKm: (data['total_green_km'] as num?)?.toDouble() ?? 0,
        level: data['level'] as int? ?? 1,
        xp: data['xp'] as int? ?? 0,
        globalRank: rank,
      );
    } catch (_) {
      return null;
    }
  }

  // ── Fetch leaderboard top 50 ──────────────────────────────────────────────
  static Future<List<LeaderEntry>> fetchLeaderboard() async {
    try {
      final data = await _db
          .from('profiles')
          .select('id, username, total_co2_kg, level')
          .order('total_co2_kg', ascending: false)
          .limit(50);

      final myId = AuthService.userId;
      return (data as List).asMap().entries.map((e) {
        final row = e.value as Map<String, dynamic>;
        return LeaderEntry(
          rank: e.key + 1,
          username: row['username'] as String? ?? 'Anonymous',
          totalCo2Kg: (row['total_co2_kg'] as num?)?.toDouble() ?? 0,
          level: row['level'] as int? ?? 1,
          isMe: row['id'] == myId,
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  // ── Unlock achievement ────────────────────────────────────────────────────
  static Future<void> unlockAchievement(String badgeKey) async {
    if (!AuthService.isSignedIn) return;
    try {
      await _db.from('achievements').upsert({
        'user_id': AuthService.userId,
        'badge_key': badgeKey,
        'unlocked_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id,badge_key');
    } catch (_) {}
  }

  // ── Fetch unlocked achievements ───────────────────────────────────────────
  static Future<Set<String>> fetchAchievements() async {
    if (!AuthService.isSignedIn) return {};
    try {
      final data = await _db
          .from('achievements')
          .select('badge_key')
          .eq('user_id', AuthService.userId);
      return {for (final row in (data as List)) row['badge_key'] as String};
    } catch (_) {
      return {};
    }
  }
}
