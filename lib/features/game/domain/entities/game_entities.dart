import 'package:equatable/equatable.dart';
import '../../../core/constants/game_constants.dart';

class Position extends Equatable {
  final int row;
  final int col;

  const Position(this.row, this.col);

  bool get isValid =>
      row >= 0 &&
      row < GameConstants.boardSize &&
      col >= 0 &&
      col < GameConstants.boardSize;

  @override
  List<Object?> get props => [row, col];

  @override
  String toString() => '($row, $col)';
}

class Piece extends Equatable {
  final int type; // whitePawn, blackPawn, whiteKing, blackKing, empty
  final int player; // playerWhite or playerBlack

  const Piece({required this.type, required this.player});

  const Piece.empty()
      : type = GameConstants.empty,
        player = 0;

  bool get isEmpty => type == GameConstants.empty;
  bool get isWhite =>
      type == GameConstants.whitePawn || type == GameConstants.whiteKing;
  bool get isBlack =>
      type == GameConstants.blackPawn || type == GameConstants.blackKing;
  bool get isKing =>
      type == GameConstants.whiteKing || type == GameConstants.blackKing;
  bool get isPawn =>
      type == GameConstants.whitePawn || type == GameConstants.blackPawn;

  Piece promoteToKing() {
    if (isWhite) return const Piece(type: GameConstants.whiteKing, player: GameConstants.playerWhite);
    return const Piece(type: GameConstants.blackKing, player: GameConstants.playerBlack);
  }

  @override
  List<Object?> get props => [type, player];
}

class Move extends Equatable {
  final Position from;
  final Position to;
  final List<Position> captures; // positions of captured pieces

  const Move({
    required this.from,
    required this.to,
    this.captures = const [],
  });

  bool get isCapture => captures.isNotEmpty;
  bool get isMultiCapture => captures.length > 1;

  @override
  List<Object?> get props => [from, to, captures];
}
