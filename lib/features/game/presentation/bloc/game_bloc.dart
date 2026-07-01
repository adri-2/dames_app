import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/game_entities.dart';
import '../../domain/usecases/game_engine.dart';
import '../../domain/usecases/minimax_engine.dart';
import '../../domain/usecases/ai_difficulty.dart';
import '../../../../core/constants/game_constants.dart';

// ─── EVENTS ────────────────────────────────────────────────────

abstract class GameEvent extends Equatable {
  @override List<Object?> get props => [];
}

class GameStarted extends GameEvent {
  final String player1Name;
  final String player2Name;
  final GameMode mode;
  final AiDifficulty aiDifficulty;

  GameStarted({
    required this.player1Name,
    required this.player2Name,
    required this.mode,
    this.aiDifficulty = AiDifficulty.medium,
  });

  @override List<Object?> get props => [player1Name, player2Name, mode, aiDifficulty];
}

class PieceSelected extends GameEvent {
  final Position position;
  PieceSelected(this.position);
  @override List<Object?> get props => [position];
}

class MoveExecuted extends GameEvent {
  final Move move;
  MoveExecuted(this.move);
  @override List<Object?> get props => [move];
}

class AiMoveComputed extends GameEvent {
  final Move move;
  AiMoveComputed(this.move);
  @override List<Object?> get props => [move];
}

class GameRestarted extends GameEvent {}
class AnimationCompleted extends GameEvent {}

// ─── STATE ─────────────────────────────────────────────────────

enum GameMode { local, vsAI, online }
enum GamePhase { idle, playing, aiThinking, animating, gameOver }

class GameState extends Equatable {
  final GameEngine? engine;
  final Position? selectedPosition;
  final List<Move> availableMoves;
  final GamePhase phase;
  final String? winnerName;
  final String player1Name;
  final String player2Name;
  final GameMode mode;
  final AiDifficulty aiDifficulty;
  final Move? lastMove;
  final String? aiThinkingMessage;

  const GameState({
    this.engine,
    this.selectedPosition,
    this.availableMoves = const [],
    this.phase = GamePhase.idle,
    this.winnerName,
    this.player1Name = 'Joueur 1',
    this.player2Name = 'Ordinateur',
    this.mode = GameMode.local,
    this.aiDifficulty = AiDifficulty.medium,
    this.lastMove,
    this.aiThinkingMessage,
  });

  GameState copyWith({
    GameEngine? engine,
    Position? selectedPosition,
    List<Move>? availableMoves,
    GamePhase? phase,
    String? winnerName,
    String? player1Name,
    String? player2Name,
    GameMode? mode,
    AiDifficulty? aiDifficulty,
    Move? lastMove,
    String? aiThinkingMessage,
    bool clearSelected = false,
    bool clearWinner = false,
    bool clearLastMove = false,
    bool clearAiMessage = false,
  }) {
    return GameState(
      engine: engine ?? this.engine,
      selectedPosition: clearSelected ? null : (selectedPosition ?? this.selectedPosition),
      availableMoves: availableMoves ?? this.availableMoves,
      phase: phase ?? this.phase,
      winnerName: clearWinner ? null : (winnerName ?? this.winnerName),
      player1Name: player1Name ?? this.player1Name,
      player2Name: player2Name ?? this.player2Name,
      mode: mode ?? this.mode,
      aiDifficulty: aiDifficulty ?? this.aiDifficulty,
      lastMove: clearLastMove ? null : (lastMove ?? this.lastMove),
      aiThinkingMessage: clearAiMessage ? null : (aiThinkingMessage ?? this.aiThinkingMessage),
    );
  }

  bool get isWhiteTurn => engine?.currentPlayer == GameConstants.playerWhite;
  String get currentPlayerName => isWhiteTurn ? player1Name : player2Name;
  bool get isAiTurn => mode == GameMode.vsAI && !isWhiteTurn;

  List<Position> get possibleDestinations => availableMoves.map((m) => m.to).toList();

  @override
  List<Object?> get props => [
        engine, selectedPosition, availableMoves, phase, winnerName,
        player1Name, player2Name, mode, aiDifficulty, lastMove, aiThinkingMessage,
      ];
}

// ─── BLOC ──────────────────────────────────────────────────────

class GameBloc extends Bloc<GameEvent, GameState> {
  MinimaxEngine? _aiEngine;
  Timer? _aiDelayTimer;

  GameBloc() : super(const GameState()) {
    on<GameStarted>(_onGameStarted);
    on<PieceSelected>(_onPieceSelected);
    on<MoveExecuted>(_onMoveExecuted);
    on<AiMoveComputed>(_onAiMoveComputed);
    on<GameRestarted>(_onGameRestarted);
    on<AnimationCompleted>(_onAnimationCompleted);
  }

  void _onGameStarted(GameStarted event, Emitter<GameState> emit) {
    _aiDelayTimer?.cancel();
    final engine = GameEngine.newGame();

    if (event.mode == GameMode.vsAI) {
      _aiEngine = MinimaxEngine(difficulty: event.aiDifficulty);
    }

    emit(state.copyWith(
      engine: engine,
      player1Name: event.player1Name,
      player2Name: event.player2Name,
      mode: event.mode,
      aiDifficulty: event.aiDifficulty,
      phase: GamePhase.playing,
      availableMoves: [],
      clearSelected: true,
      clearWinner: true,
      clearLastMove: true,
      clearAiMessage: true,
    ));
  }

  void _onPieceSelected(PieceSelected event, Emitter<GameState> emit) {
    final engine = state.engine;
    if (engine == null) return;
    if (state.phase != GamePhase.playing) return;
    if (state.isAiTurn) return; // Block input during AI turn

    final pos = event.position;
    final piece = engine.board[pos.row][pos.col];

    // Tap on a possible destination → execute move
    if (state.selectedPosition != null && state.possibleDestinations.contains(pos)) {
      final move = state.availableMoves.firstWhere((m) => m.to == pos);
      add(MoveExecuted(move));
      return;
    }

    // Select own piece
    if (!piece.isEmpty && piece.player == engine.currentPlayer) {
      final allValid = engine.getValidMoves();
      final validFromThis = allValid.where((m) => m.from == pos).toList();

      if (validFromThis.isNotEmpty) {
        emit(state.copyWith(selectedPosition: pos, availableMoves: validFromThis));
      } else {
        emit(state.copyWith(clearSelected: true, availableMoves: []));
      }
    } else {
      emit(state.copyWith(clearSelected: true, availableMoves: []));
    }
  }

  Future<void> _onMoveExecuted(MoveExecuted event, Emitter<GameState> emit) async {
    final engine = state.engine;
    if (engine == null) return;

    final success = engine.applyMove(event.move);
    if (!success) return;

    if (engine.isGameOver) {
      _handleGameOver(engine, event.move, emit);
      return;
    }

    emit(state.copyWith(
      engine: engine,
      phase: GamePhase.playing,
      lastMove: event.move,
      clearSelected: true,
      availableMoves: [],
    ));

    // Trigger AI move if it's AI's turn
    if (state.mode == GameMode.vsAI && engine.currentPlayer == GameConstants.playerBlack) {
      _triggerAiMove(engine, emit);
    }
  }

  void _triggerAiMove(GameEngine engine, Emitter<GameState> emit) {
    final difficulty = state.aiDifficulty;
    final message = _getThinkingMessage(difficulty);

    emit(state.copyWith(
      phase: GamePhase.aiThinking,
      aiThinkingMessage: message,
    ));

    // Simulate "thinking" delay then compute
    _aiDelayTimer = Timer(Duration(milliseconds: difficulty.thinkingDelayMs), () {
      _computeAiMove(engine);
    });
  }

  Future<void> _computeAiMove(GameEngine engine) async {
    final aiEngine = _aiEngine;
    if (aiEngine == null) return;

    final move = await aiEngine.findBestMove(engine);
    if (move != null) {
      add(AiMoveComputed(move));
    }
  }

  Future<void> _onAiMoveComputed(AiMoveComputed event, Emitter<GameState> emit) async {
    final engine = state.engine;
    if (engine == null) return;

    final success = engine.applyMove(event.move);
    if (!success) return;

    if (engine.isGameOver) {
      _handleGameOver(engine, event.move, emit);
      return;
    }

    emit(state.copyWith(
      engine: engine,
      phase: GamePhase.playing,
      lastMove: event.move,
      clearSelected: true,
      availableMoves: [],
      clearAiMessage: true,
    ));
  }

  void _handleGameOver(GameEngine engine, Move lastMove, Emitter<GameState> emit) {
    String? winner;
    if (engine.gameStatus == GameConstants.resultWhiteWins) winner = state.player1Name;
    else if (engine.gameStatus == GameConstants.resultBlackWins) winner = state.player2Name;

    emit(state.copyWith(
      engine: engine,
      phase: GamePhase.animating,
      winnerName: winner,
      lastMove: lastMove,
      clearSelected: true,
      availableMoves: [],
      clearAiMessage: true,
    ));
  }

  void _onGameRestarted(GameRestarted event, Emitter<GameState> emit) {
    add(GameStarted(
      player1Name: state.player1Name,
      player2Name: state.player2Name,
      mode: state.mode,
      aiDifficulty: state.aiDifficulty,
    ));
  }

  void _onAnimationCompleted(AnimationCompleted event, Emitter<GameState> emit) {
    emit(state.copyWith(phase: GamePhase.gameOver));
  }

  String _getThinkingMessage(AiDifficulty diff) {
    switch (diff) {
      case AiDifficulty.easy:
        return 'Réflexion...';
      case AiDifficulty.medium:
        return 'Calcul en cours...';
      case AiDifficulty.hard:
        return 'Analyse approfondie...';
    }
  }

  @override
  Future<void> close() {
    _aiDelayTimer?.cancel();
    return super.close();
  }
}
