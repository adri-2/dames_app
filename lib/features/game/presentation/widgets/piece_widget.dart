import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../domain/entities/game_entities.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/game_constants.dart';

class PieceWidget extends StatelessWidget {
  final Piece piece;
  final bool isSelected;

  const PieceWidget({
    super.key,
    required this.piece,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _getPieceColor(),
          border: Border.all(
            color: isSelected ? AppColors.gold : _getBorderColor(),
            width: isSelected ? 3 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isSelected ? AppColors.gold : _getShadowColor())
                  .withOpacity(isSelected ? 0.8 : 0.4),
              blurRadius: isSelected ? 12 : 6,
              spreadRadius: isSelected ? 2 : 0,
            ),
          ],
          gradient: _getGradient(),
        ),
        child: piece.isKing ? _buildKingIndicator() : null,
      ),
    )
        .animate(target: isSelected ? 1 : 0)
        .scaleXY(begin: 1.0, end: 1.1, curve: Curves.easeOut);
  }

  Widget _buildKingIndicator() {
    return Center(
      child: Icon(
        Icons.star_rounded,
        color: piece.isWhite
            ? AppColors.goldDark.withOpacity(0.8)
            : AppColors.goldLight.withOpacity(0.9),
        size: 16,
      ),
    );
  }

  Color _getPieceColor() {
    switch (piece.type) {
      case GameConstants.whitePawn:
        return AppColors.pawnWhite;
      case GameConstants.blackPawn:
        return AppColors.pawnBlack;
      case GameConstants.whiteKing:
        return AppColors.pawnWhite;
      case GameConstants.blackKing:
        return AppColors.pawnBlack;
      default:
        return Colors.transparent;
    }
  }

  Color _getBorderColor() {
    return piece.isWhite
        ? AppColors.goldDark.withOpacity(0.6)
        : AppColors.gold.withOpacity(0.4);
  }

  Color _getShadowColor() {
    return piece.isWhite ? Colors.white : Colors.black;
  }

  RadialGradient? _getGradient() {
    if (piece.isWhite) {
      return RadialGradient(
        center: const Alignment(-0.3, -0.3),
        radius: 0.8,
        colors: [
          Colors.white.withOpacity(0.9),
          AppColors.pawnWhite,
          AppColors.pawnWhite.withOpacity(0.8),
        ],
      );
    } else {
      return RadialGradient(
        center: const Alignment(-0.3, -0.3),
        radius: 0.8,
        colors: [
          const Color(0xFF3A2010),
          AppColors.pawnBlack,
          const Color(0xFF0A0500),
        ],
      );
    }
  }
}
