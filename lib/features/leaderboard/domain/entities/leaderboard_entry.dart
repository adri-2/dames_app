import 'package:equatable/equatable.dart';
import '../../../auth/domain/entities/player.dart';

class LeaderboardEntry extends Equatable {
  final int rank;
  final Player player;

  const LeaderboardEntry({required this.rank, required this.player});

  @override
  List<Object?> get props => [rank, player];
}
