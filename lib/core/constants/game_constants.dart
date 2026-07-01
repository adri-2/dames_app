class GameConstants {
  // Board
  static const int boardSize = 10;
  static const int totalSquares = 50; // Only dark squares count

  // Players
  static const int playerWhite = 1;
  static const int playerBlack = 2;

  // Piece types
  static const int empty = 0;
  static const int whitePawn = 1;
  static const int blackPawn = 2;
  static const int whiteKing = 3;
  static const int blackKing = 4;

  // Game results
  static const String resultWhiteWins = 'white_wins';
  static const String resultBlackWins = 'black_wins';
  static const String resultDraw = 'draw';
  static const String resultInProgress = 'in_progress';
}
