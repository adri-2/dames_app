import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../domain/entities/game_entities.dart';
import '../bloc/game_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/game_constants.dart';
import 'piece_widget.dart';

class BoardWidget extends StatelessWidget {
  const BoardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameBloc, GameState>(
      builder: (context, state) {
        if (state.engine == null) return const SizedBox.shrink();

        return AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.gold, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: GameConstants.boardSize,
              ),
              itemCount: GameConstants.boardSize * GameConstants.boardSize,
              itemBuilder: (context, index) {
                final row = index ~/ GameConstants.boardSize;
                final col = index % GameConstants.boardSize;
                return _buildSquare(context, state, row, col);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildSquare(BuildContext context, GameState state, int row, int col) {
    final isDarkSquare = (row + col) % 2 == 1;
    final pos = Position(row, col);
    final piece = state.engine!.board[row][col];

    final isSelected = state.selectedPosition == pos;
    final isPossibleDest = state.possibleDestinations.contains(pos);
    final isCapturePos = state.availableMoves
        .expand((m) => m.captures)
        .contains(pos);
    final isLastMoveFrom = state.lastMove?.from == pos;
    final isLastMoveTo = state.lastMove?.to == pos;
    final isLastMoveCapture = state.lastMove?.captures.contains(pos) ?? false;

    Color squareColor;
    if (!isDarkSquare) {
      squareColor = AppColors.boardLight;
    } else {
      squareColor = AppColors.boardDark;
    }

    Widget squareContent = const SizedBox.expand();

    if (isDarkSquare) {
      // Highlight overlays
      List<Widget> overlays = [];

      if (isLastMoveFrom || isLastMoveTo) {
        overlays.add(Container(color: AppColors.lastMove));
      }
      if (isLastMoveCapture) {
        overlays.add(Container(
          color: AppColors.error.withOpacity(0.3),
        ));
      }
      if (isSelected) {
        overlays.add(Container(color: AppColors.selectedTile));
      }
      if (isPossibleDest && piece.isEmpty) {
        overlays.add(
          Center(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: AppColors.possibleMove,
              child: Center(
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold.withOpacity(0.7),
                  ),
                ),
              ),
            ),
          ),
        );
      }
      if (isPossibleDest && !piece.isEmpty) {
        // Capture indicator
        overlays.add(Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.error, width: 2),
            color: AppColors.error.withOpacity(0.2),
          ),
        ));
      }

      squareContent = Stack(
        children: [
          ...overlays,
          if (!piece.isEmpty)
            GestureDetector(
              onTap: () => context.read<GameBloc>().add(PieceSelected(pos)),
              child: PieceWidget(
                piece: piece,
                isSelected: isSelected,
              ),
            )
          else
            GestureDetector(
              onTap: isPossibleDest
                  ? () => context.read<GameBloc>().add(PieceSelected(pos))
                  : null,
              child: SizedBox.expand(),
            ),
        ],
      );
    }

    return GestureDetector(
      onTap: isDarkSquare && !piece.isEmpty
          ? null // handled by PieceWidget
          : (isDarkSquare && isPossibleDest
              ? () => context.read<GameBloc>().add(PieceSelected(pos))
              : null),
      child: Container(
        color: squareColor,
        child: squareContent,
      ),
    );
  }
}
