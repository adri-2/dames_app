import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/domain/entities/player.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/game/domain/usecases/ai_difficulty.dart';
import 'features/game/presentation/screens/home_screen.dart';
import 'features/game/presentation/screens/game_screen.dart';
import 'features/game/presentation/screens/difficulty_selection_screen.dart';
import 'features/game/presentation/bloc/game_bloc.dart';
import 'features/leaderboard/presentation/bloc/leaderboard_bloc.dart';
import 'features/leaderboard/presentation/screens/leaderboard_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'service_locator.dart';

final sl = ServiceLocator.instance;

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => BlocProvider(
        create: (_) => AuthBloc(
          loginOrRegister: sl.loginOrRegister,
          loadCurrent: sl.loadCurrentPlayer,
          logout: sl.logout,
        ),
        child: const LoginScreen(),
      ),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) {
        final player = state.extra as Player;
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => AuthBloc(
                loginOrRegister: sl.loginOrRegister,
                loadCurrent: sl.loadCurrentPlayer,
                logout: sl.logout,
              )..add(AuthCheckRequested()),
            ),
          ],
          child: HomeScreen(player: player),
        );
      },
    ),

    // ── AI Difficulty Selection ──────────────────────────────
    GoRoute(
      path: '/game/difficulty',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return DifficultySelectionScreen(
          playerName: extra['playerName'] as String,
          playerId: extra['playerId'] as String,
        );
      },
    ),

    // ── Local 1v1 ────────────────────────────────────────────
    GoRoute(
      path: '/game/local',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return BlocProvider(
          create: (_) => GameBloc(),
          child: GameScreen(
            player1Name: extra['player1'] as String? ?? 'Joueur 1',
            player2Name: extra['player2'] as String? ?? 'Joueur 2',
            player1Id: extra['player1Id'] as String?,
            mode: GameMode.local,
          ),
        );
      },
    ),

    // ── VS AI ────────────────────────────────────────────────
    GoRoute(
      path: '/game/ai',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        return BlocProvider(
          create: (_) => GameBloc(),
          child: GameScreen(
            player1Name: extra['playerName'] as String? ?? 'Joueur',
            player2Name: 'Ordinateur',
            player1Id: extra['playerId'] as String?,
            mode: GameMode.vsAI,
            aiDifficulty: extra['difficulty'] as AiDifficulty? ?? AiDifficulty.medium,
          ),
        );
      },
    ),

    // ── Leaderboard ──────────────────────────────────────────
    GoRoute(
      path: '/leaderboard',
      builder: (context, state) {
        final currentPlayerId = state.extra as String?;
        return BlocProvider(
          create: (_) => LeaderboardBloc(
            getLeaderboard: sl.getLeaderboard,
            currentPlayerId: currentPlayerId,
          ),
          child: LeaderboardScreen(currentPlayerId: currentPlayerId),
        );
      },
    ),

    // ── Profile ──────────────────────────────────────────────
    GoRoute(
      path: '/profile',
      builder: (context, state) {
        final player = state.extra as Player;
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => AuthBloc(
                loginOrRegister: sl.loginOrRegister,
                loadCurrent: sl.loadCurrentPlayer,
                logout: sl.logout,
              ),
            ),
          ],
          child: ProfileScreen(player: player),
        );
      },
    ),
  ],
);
