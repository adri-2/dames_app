import 'package:equatable/equatable.dart';
import '../../../../core/constants/game_constants.dart';
import '../entities/game_entities.dart';

/// French checkers engine (10x10) — updated with cloned constructor for AI
class GameEngine {
  List<List<Piece>> board;
  int currentPlayer;
  String gameStatus;
  List<Move> moveHistory;
  int whitePieceCount;
  int blackPieceCount;
  int movesWithoutCapture;

  GameEngine._({
    required this.board,
    required this.currentPlayer,
    required this.gameStatus,
    required this.moveHistory,
    required this.whitePieceCount,
    required this.blackPieceCount,
    required this.movesWithoutCapture,
  });

  /// Fresh game
  factory GameEngine.newGame() {
    final board = _createInitialBoard();
    return GameEngine._(
      board: board,
      currentPlayer: GameConstants.playerWhite,
      gameStatus: GameConstants.resultInProgress,
      moveHistory: [],
      whitePieceCount: 20,
      blackPieceCount: 20,
      movesWithoutCapture: 0,
    );
  }

  /// Clone constructor — used by MinimaxEngine for simulations
  factory GameEngine.cloned({
    required List<List<Piece>> board,
    required int currentPlayer,
    required String gameStatus,
    required List<Move> moveHistory,
    required int whitePieceCount,
    required int blackPieceCount,
    required int movesWithoutCapture,
  }) {
    return GameEngine._(
      board: board,
      currentPlayer: currentPlayer,
      gameStatus: gameStatus,
      moveHistory: moveHistory,
      whitePieceCount: whitePieceCount,
      blackPieceCount: blackPieceCount,
      movesWithoutCapture: movesWithoutCapture,
    );
  }

  static List<List<Piece>> _createInitialBoard() {
    final board = List.generate(
      GameConstants.boardSize,
      (_) => List.generate(GameConstants.boardSize, (_) => const Piece.empty()),
    );
    for (int row = 0; row < GameConstants.boardSize; row++) {
      for (int col = 0; col < GameConstants.boardSize; col++) {
        if ((row + col) % 2 == 1) {
          if (row < 4) {
            board[row][col] = const Piece(
              type: GameConstants.blackPawn, player: GameConstants.playerBlack,
            );
          } else if (row >= 6) {
            board[row][col] = const Piece(
              type: GameConstants.whitePawn, player: GameConstants.playerWhite,
            );
          }
        }
      }
    }
    return board;
  }

  List<List<Piece>> _copyBoard() =>
      board.map((row) => List<Piece>.from(row)).toList();

  List<Move> getValidMoves() {
    final captureMoves = _getAllCaptureMoves(currentPlayer, board);
    if (captureMoves.isNotEmpty) {
      final maxCaptures = captureMoves.map((m) => m.captures.length).reduce((a, b) => a > b ? a : b);
      return captureMoves.where((m) => m.captures.length == maxCaptures).toList();
    }
    return _getAllSimpleMoves(currentPlayer, board);
  }

  List<Move> getValidMovesForPiece(Position pos) {
    final allValid = getValidMoves();
    return allValid.where((m) => m.from == pos).toList();
  }

  bool applyMove(Move move) {
    if (gameStatus != GameConstants.resultInProgress) return false;
    final validMoves = getValidMoves();
    if (!validMoves.contains(move)) return false;

    final newBoard = _copyBoard();
    final piece = newBoard[move.from.row][move.from.col];
    newBoard[move.to.row][move.to.col] = piece;
    newBoard[move.from.row][move.from.col] = const Piece.empty();

    for (final capture in move.captures) {
      if (newBoard[capture.row][capture.col].isWhite) whitePieceCount--;
      if (newBoard[capture.row][capture.col].isBlack) blackPieceCount--;
      newBoard[capture.row][capture.col] = const Piece.empty();
    }

    // Promotion
    final movedPiece = newBoard[move.to.row][move.to.col];
    if (movedPiece.isWhite && move.to.row == 0 && movedPiece.isPawn) {
      newBoard[move.to.row][move.to.col] = movedPiece.promoteToKing();
    } else if (movedPiece.isBlack && move.to.row == 9 && movedPiece.isPawn) {
      newBoard[move.to.row][move.to.col] = movedPiece.promoteToKing();
    }

    board = newBoard;
    moveHistory.add(move);
    movesWithoutCapture = move.isCapture ? 0 : movesWithoutCapture + 1;
    currentPlayer = currentPlayer == GameConstants.playerWhite
        ? GameConstants.playerBlack
        : GameConstants.playerWhite;

    _checkGameOver();
    return true;
  }

  void _checkGameOver() {
    if (movesWithoutCapture >= 50) {
      gameStatus = GameConstants.resultDraw;
      return;
    }
    final moves = getValidMoves();
    if (moves.isEmpty) {
      gameStatus = currentPlayer == GameConstants.playerWhite
          ? GameConstants.resultBlackWins
          : GameConstants.resultWhiteWins;
      return;
    }
    if (whitePieceCount == 0) gameStatus = GameConstants.resultBlackWins;
    else if (blackPieceCount == 0) gameStatus = GameConstants.resultWhiteWins;
  }

  bool get isGameOver => gameStatus != GameConstants.resultInProgress;

  // ─── Move generation ───────────────────────────────────────

  List<Move> _getAllCaptureMoves(int player, List<List<Piece>> b) {
    final moves = <Move>[];
    for (int r = 0; r < 10; r++) {
      for (int c = 0; c < 10; c++) {
        final piece = b[r][c];
        if (piece.isEmpty || piece.player != player) continue;
        final pos = Position(r, c);
        moves.addAll(piece.isKing ? _getKingCaptures(pos, b, []) : _getPawnCaptures(pos, b, []));
      }
    }
    return moves;
  }

  List<Move> _getAllSimpleMoves(int player, List<List<Piece>> b) {
    final moves = <Move>[];
    for (int r = 0; r < 10; r++) {
      for (int c = 0; c < 10; c++) {
        final piece = b[r][c];
        if (piece.isEmpty || piece.player != player) continue;
        final pos = Position(r, c);
        moves.addAll(piece.isKing ? _getKingSimpleMoves(pos, b) : _getPawnSimpleMoves(pos, b));
      }
    }
    return moves;
  }

  List<Move> _getPawnSimpleMoves(Position pos, List<List<Piece>> b) {
    final moves = <Move>[];
    final piece = b[pos.row][pos.col];
    final direction = piece.isWhite ? -1 : 1;
    for (final dc in [-1, 1]) {
      final newPos = Position(pos.row + direction, pos.col + dc);
      if (newPos.isValid && b[newPos.row][newPos.col].isEmpty) {
        moves.add(Move(from: pos, to: newPos));
      }
    }
    return moves;
  }

  List<Move> _getPawnCaptures(Position pos, List<List<Piece>> b, List<Position> alreadyCaptured) {
    final piece = b[pos.row][pos.col];
    final opponent = piece.isWhite ? GameConstants.playerBlack : GameConstants.playerWhite;
    final captures = <Move>[];
    for (final dr in [-1, 1]) {
      for (final dc in [-1, 1]) {
        final capturePos = Position(pos.row + dr, pos.col + dc);
        final landPos = Position(pos.row + dr * 2, pos.col + dc * 2);
        if (!capturePos.isValid || !landPos.isValid) continue;
        final target = b[capturePos.row][capturePos.col];
        if (target.isEmpty || target.player != opponent) continue;
        if (alreadyCaptured.contains(capturePos)) continue;
        if (!b[landPos.row][landPos.col].isEmpty) continue;
        final newBoard = b.map((row) => List<Piece>.from(row)).toList();
        newBoard[landPos.row][landPos.col] = newBoard[pos.row][pos.col];
        newBoard[pos.row][pos.col] = const Piece.empty();
        final newCaptured = [...alreadyCaptured, capturePos];
        final further = _getPawnCaptures(landPos, newBoard, newCaptured);
        if (further.isEmpty) {
          captures.add(Move(from: pos, to: landPos, captures: newCaptured));
        } else {
          for (final f in further) {
            captures.add(Move(from: pos, to: f.to, captures: f.captures));
          }
        }
      }
    }
    return captures;
  }

  List<Move> _getKingSimpleMoves(Position pos, List<List<Piece>> b) {
    final moves = <Move>[];
    for (final dr in [-1, 1]) {
      for (final dc in [-1, 1]) {
        int r = pos.row + dr; int c = pos.col + dc;
        while (r >= 0 && r < 10 && c >= 0 && c < 10) {
          if (!b[r][c].isEmpty) break;
          moves.add(Move(from: pos, to: Position(r, c)));
          r += dr; c += dc;
        }
      }
    }
    return moves;
  }

  List<Move> _getKingCaptures(Position pos, List<List<Piece>> b, List<Position> alreadyCaptured) {
    final piece = b[pos.row][pos.col];
    final opponent = piece.isWhite ? GameConstants.playerBlack : GameConstants.playerWhite;
    final captures = <Move>[];
    for (final dr in [-1, 1]) {
      for (final dc in [-1, 1]) {
        int r = pos.row + dr; int c = pos.col + dc;
        Position? capturePos;
        while (r >= 0 && r < 10 && c >= 0 && c < 10) {
          final current = b[r][c];
          if (!current.isEmpty) {
            if (current.player == opponent && !alreadyCaptured.contains(Position(r, c))) {
              capturePos = Position(r, c);
            }
            break;
          }
          r += dr; c += dc;
        }
        if (capturePos == null) continue;
        r = capturePos.row + dr; c = capturePos.col + dc;
        while (r >= 0 && r < 10 && c >= 0 && c < 10) {
          if (!b[r][c].isEmpty) break;
          final landPos = Position(r, c);
          final newBoard = b.map((row) => List<Piece>.from(row)).toList();
          newBoard[landPos.row][landPos.col] = newBoard[pos.row][pos.col];
          newBoard[pos.row][pos.col] = const Piece.empty();
          final newCaptured = [...alreadyCaptured, capturePos!];
          final further = _getKingCaptures(landPos, newBoard, newCaptured);
          if (further.isEmpty) {
            captures.add(Move(from: pos, to: landPos, captures: newCaptured));
          } else {
            for (final f in further) {
              captures.add(Move(from: pos, to: f.to, captures: f.captures));
            }
          }
          r += dr; c += dc;
        }
      }
    }
    return captures;
  }
}
