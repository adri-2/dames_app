import 'features/auth/data/datasources/player_supabase_datasource.dart';
import 'features/auth/data/repositories/player_repository_impl.dart';
import 'features/auth/domain/repositories/player_repository.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/leaderboard/domain/usecases/leaderboard_usecases.dart';

/// Simple service locator (replace with get_it or injectable if needed)
class ServiceLocator {
  static ServiceLocator? _instance;
  static ServiceLocator get instance => _instance ??= ServiceLocator._();
  ServiceLocator._();

  // ── Datasources ──────────────────────────────────────────────
  late final PlayerSupabaseDatasource playerDatasource =
      PlayerSupabaseDatasource();

  // ── Repositories ─────────────────────────────────────────────
  late final PlayerRepository playerRepository =
      PlayerRepositoryImpl(playerDatasource);

  // ── Use Cases ────────────────────────────────────────────────
  late final LoginOrRegisterUseCase loginOrRegister =
      LoginOrRegisterUseCase(playerRepository);

  late final LoadCurrentPlayerUseCase loadCurrentPlayer =
      LoadCurrentPlayerUseCase(playerRepository);

  late final LogoutUseCase logout = LogoutUseCase();

  late final GetLeaderboardUseCase getLeaderboard =
      GetLeaderboardUseCase(playerDatasource);
}
