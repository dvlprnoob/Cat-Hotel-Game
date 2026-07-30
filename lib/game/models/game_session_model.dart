import '../enums/game_status.dart';
import 'level_model.dart';

class GameSessionModel {
  GameSessionModel({
    required this.level,
    Duration? remainingTime,
    this.earnedCoins = 0,
    this.servedCats = 0,
    this.angryCats = 0,
    int? targetCoins,
    this.status = GameStatus.ready,
  }) : remainingTime = remainingTime ?? level.duration,
       targetCoins = targetCoins ?? level.targetCoins;

  final LevelModel level;
  Duration remainingTime;
  int earnedCoins;
  int servedCats;
  int angryCats;
  final int targetCoins;
  GameStatus status;

  bool get hasReachedTarget => earnedCoins >= targetCoins;

  bool get isTimeUp => remainingTime <= Duration.zero;
}
