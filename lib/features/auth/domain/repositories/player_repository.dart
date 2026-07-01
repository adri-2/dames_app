import '../entities/player.dart';

abstract class PlayerRepository {
  /// Find player by username. Returns null if not found.
  Future<Player?> getByUsername(String username);

  /// Find player by id. Returns null if not found.
  Future<Player?> getById(String id);

  /// Create a new player. Throws if username already taken.
  Future<Player> create(String username);

  /// Update last_seen_at for a player.
  Future<void> touchLastSeen(String playerId);

  /// Get top N players sorted by wins.
  Future<List<Player>> getLeaderboard({int limit = 50});

  /// Get player rank in leaderboard.
  Future<int> getRank(String playerId);
}
