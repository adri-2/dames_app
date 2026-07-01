/// App-wide constants
/// ⚠️  Remplacer SUPABASE_URL et SUPABASE_ANON_KEY par vos valeurs réelles
///    (Supabase Dashboard > Settings > API)
class AppConstants {
  // ── Supabase ────────────────────────────────────────────────
  static const String supabaseUrl = environment['SUPABASE_URL'] ?? 'VOTRE_URL';
  static const String supabaseAnonKey = environment['SUPABASE_ANON_KEY'] ?? 'VOTRE_ANON_KEY';

  // ── SharedPreferences keys ──────────────────────────────────
  static const String prefPlayerName = 'player_name';
  static const String prefPlayerId   = 'player_id';

  // ── Leaderboard ─────────────────────────────────────────────
  static const int leaderboardPageSize = 50;

  // ── Game ────────────────────────────────────────────────────
  static const int roomCodeLength = 6;
}
