import 'package:supabase_flutter/supabase_flutter.dart';

// ─── Supabase credentials ─────────────────────────────────────────────────────
// Replace with your Supabase project values from:
// https://app.supabase.com → Project Settings → API
const kSupabaseUrl  = 'https://rqxrkspzuarkgmwnextz.supabase.co';
const kSupabaseAnon = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJxeHJrc3B6dWFya2dtd25leHR6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgzNzkwMzQsImV4cCI6MjA5Mzk1NTAzNH0.GKlBlLTmYvRgWRgvw7QFCXVt1wUqgfGLt3UNBGKjLg0';

// ─── Auth Service ─────────────────────────────────────────────────────────────
class AuthService {
  static final _client = Supabase.instance.client;

  static User? get currentUser => _client.auth.currentUser;
  static bool  get isSignedIn  => currentUser != null;
  static String get userId     => currentUser?.id ?? '';
  static String get userEmail  => currentUser?.email ?? '';

  /// Sign up with email + password, then create a profile row.
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    final res = await _client.auth.signUp(email: email, password: password, data: {'username': username});
    if (res.user != null) {
      // Create profile (ignore duplicate key errors — trigger may already do it)
      try {
        await _client.from('profiles').upsert({
          'id': res.user!.id,
          'username': username,
          'total_co2_kg': 0,
          'total_green_km': 0,
          'level': 1,
          'xp': 0,
        });
      } catch (_) {}
    }
    return res;
  }

  /// Sign in with email + password.
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) => _client.auth.signInWithPassword(email: email, password: password);

  /// Sign out current user.
  static Future<void> signOut() => _client.auth.signOut();

  /// Listen to auth state changes.
  static Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}
